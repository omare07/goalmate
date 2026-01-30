import { prisma } from '../config/database.js';
import type { AnalyticsEvent } from '../../prisma/generated/prisma/index.js';

export enum AnalyticsEventType {
  TASK_COMPLETED = 'TASK_COMPLETED',
  TASK_CREATED = 'TASK_CREATED',
  TASK_DELETED = 'TASK_DELETED',
  NOTE_CREATED = 'NOTE_CREATED',
  NOTE_UPDATED = 'NOTE_UPDATED',
  NOTE_DELETED = 'NOTE_DELETED',
  MEAL_LOGGED = 'MEAL_LOGGED',
  APP_OPENED = 'APP_OPENED',
  INSIGHT_VIEWED = 'INSIGHT_VIEWED',
}

export interface TrackEventData {
  userId: string;
  eventType: AnalyticsEventType | string;
  eventData?: any;
  occurredAt?: Date;
}

export class AnalyticsService {
  /**
   * Track a new analytics event
   */
  async trackEvent(data: TrackEventData): Promise<AnalyticsEvent> {
    const event = await prisma.analyticsEvent.create({
      data: {
        userId: data.userId,
        eventType: data.eventType,
        eventData: data.eventData ?? null,
        occurredAt: data.occurredAt ?? new Date(),
      },
    });

    // Trigger background aggregation
    // In a production app, this might be handled by a worker queue
    // For now, we'll do it synchronously or fire-and-forget
    this.updateAggregations(data.userId, data.occurredAt ?? new Date(), data.eventType).catch(err => {
      console.error('Failed to update aggregations:', err);
    });

    return event;
  }

  /**
   * Update task and note aggregations for a specific user and date
   */
  private async updateAggregations(userId: string, dateObj: Date, eventType: string) {
    const dateStr = dateObj.toISOString().split('T')[0]!; // YYYY-MM-DD

    if (eventType.startsWith('TASK_')) {
      await this.updateTaskAggregation(userId, dateStr);
    } else if (eventType.startsWith('NOTE_')) {
      await this.updateNoteAggregation(userId, dateStr);
    }
  }

  private async updateTaskAggregation(userId: string, dateStr: string) {
    const startOfDay = new Date(dateStr);
    const endOfDay = new Date(dateStr);
    endOfDay.setDate(endOfDay.getDate() + 1);

    // Count tasks created today
    const tasksCreated = await prisma.task.count({
      where: {
        userId,
        createdAt: {
          gte: startOfDay,
          lt: endOfDay,
        },
      },
    });

    // Count tasks completed today
    const tasksCompleted = await prisma.task.count({
      where: {
        userId,
        status: 'completed',
        completedAt: {
          gte: startOfDay,
          lt: endOfDay,
        },
      },
    });

    // Get productive hours (hours where tasks were completed)
    const completedTasks = await prisma.task.findMany({
      where: {
        userId,
        status: 'completed',
        completedAt: {
          gte: startOfDay,
          lt: endOfDay,
        },
      },
      select: { completedAt: true },
    });

    const productiveHours = Array.from(new Set(
      completedTasks
        .filter(t => t.completedAt !== null)
        .map(t => new Date(t.completedAt!).getHours())
    )).sort((a, b) => a - b);

    const totalTasksDueToday = await prisma.task.count({
        where: {
            userId,
            dueDate: {
                gte: startOfDay,
                lt: endOfDay
            }
        }
    });

    const completionRate = totalTasksDueToday > 0 ? tasksCompleted / totalTasksDueToday : 0;

    await prisma.taskAggregation.upsert({
      where: { userId_date: { userId, date: dateStr } },
      create: {
        userId,
        date: dateStr,
        tasksCreated,
        tasksCompleted,
        completionRate,
        productiveHours,
      },
      update: {
        tasksCreated,
        tasksCompleted,
        completionRate,
        productiveHours,
      },
    });
  }

  private async updateNoteAggregation(userId: string, dateStr: string) {
    const startOfDay = new Date(dateStr);
    const endOfDay = new Date(dateStr);
    endOfDay.setDate(endOfDay.getDate() + 1);

    const notes = await prisma.note.findMany({
      where: {
        userId,
        createdAt: {
          gte: startOfDay,
          lt: endOfDay,
        },
      },
      select: { content: true, tags: true, category: true },
    });

    const notesCreated = notes.length;
    const totalWordCount = notes.reduce((sum, note) => sum + note.content.split(/\s+/).length, 0);
    const tagsUsed = Array.from(new Set(notes.flatMap(note => note.tags)));
    const categoriesUsed = Array.from(new Set(notes.map(note => note.category).filter((c): c is string => c !== null)));

    await prisma.noteAggregation.upsert({
      where: { userId_date: { userId, date: dateStr } },
      create: {
        userId,
        date: dateStr,
        notesCreated,
        totalWordCount,
        tagsUsed,
        categoriesUsed,
      },
      update: {
        notesCreated,
        totalWordCount,
        tagsUsed,
        categoriesUsed,
      },
    });
  }

  /**
   * Get productivity stats for a date range
   */
  async getProductivityStats(userId: string, startDate: string, endDate: string) {
    return await prisma.taskAggregation.findMany({
      where: {
        userId,
        date: {
          gte: startDate,
          lte: endDate,
        },
      },
      orderBy: { date: 'asc' },
    });
  }

  /**
   * Get diet stats for a date range
   */
  async getDietStats(userId: string, startDate: string, endDate: string) {
    return await prisma.dailyNutrientTotal.findMany({
      where: {
        userId,
        date: {
          gte: startDate,
          lte: endDate,
        },
      },
      orderBy: { date: 'asc' },
    });
  }

  /**
   * Get note stats for a date range
   */
  async getNoteStats(userId: string, startDate: string, endDate: string) {
    return await prisma.noteAggregation.findMany({
      where: {
        userId,
        date: {
          gte: startDate,
          lte: endDate,
        },
      },
      orderBy: { date: 'asc' },
    });
  }
  
  /**
   * Calculate current streak for a user
   */
  async calculateStreak(userId: string): Promise<number> {
      // For now, let's base streak on diet logging or task completion
      // We'll check how many consecutive days have at least one activity
      const today = new Date().toISOString().split('T')[0]!;
      let currentDate = new Date(today);
      let streak = 0;
      
      while (true) {
          const dateStr = currentDate.toISOString().split('T')[0]!;
          
          const hasActivity = await this.hasActivityOnDate(userId, dateStr);
          if (!hasActivity) {
              // If today is not logged, but yesterday was, the streak is still active until today's end
              // But for simplicity, we'll just stop if a day is missed.
              if (streak === 0 && dateStr === today) {
                  // Check yesterday
                  currentDate.setDate(currentDate.getDate() - 1);
                  continue;
              }
              break;
          }
          
          streak++;
          currentDate.setDate(currentDate.getDate() - 1);
          
          // Safety break
          if (streak > 365) break;
      }
      
      return streak;
  }
  
  private async hasActivityOnDate(userId: string, dateStr: string): Promise<boolean> {
      // Check if user logged a meal, completed a task, or created a note
      const mealCount = await prisma.mealLog.count({
          where: {
              userId,
              loggedAt: {
                  gte: new Date(dateStr),
                  lt: new Date(new Date(dateStr).getTime() + 86400000)
              }
          }
      });
      if (mealCount > 0) return true;
      
      const taskCount = await prisma.task.count({
          where: {
              userId,
              completedAt: {
                  gte: new Date(dateStr),
                  lt: new Date(new Date(dateStr).getTime() + 86400000)
              }
          }
      });
      if (taskCount > 0) return true;
      
      const noteCount = await prisma.note.count({
          where: {
              userId,
              createdAt: {
                  gte: new Date(dateStr),
                  lt: new Date(new Date(dateStr).getTime() + 86400000)
              }
          }
      });
      return noteCount > 0;
  }
}

export const analyticsService = new AnalyticsService();
