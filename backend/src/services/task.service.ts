import { prisma } from '../config/database.js';
import type { Task, Subtask, Prisma } from '../../prisma/generated/prisma/index.js';
import { notificationService } from './notification.service.js';
import { analyticsService, AnalyticsEventType } from './analytics.service.js';

export interface CreateTaskData {
  userId: string;
  title: string;
  description?: string | null | undefined;
  priority?: string | undefined;
  status?: string | undefined;
  dueDate?: Date | null | undefined;
  dueTime?: string | null | undefined;
  isTimeSensitive?: boolean | undefined;
  isRecurring?: boolean | undefined;
  recurringPattern?: string | null | undefined;
  tags?: string[] | undefined;
  notifyBefore?: number | null | undefined;
}

export interface UpdateTaskData {
  title?: string | undefined;
  description?: string | null | undefined;
  priority?: string | undefined;
  status?: string | undefined;
  dueDate?: Date | null | undefined;
  dueTime?: string | null | undefined;
  isTimeSensitive?: boolean | undefined;
  isRecurring?: boolean | undefined;
  recurringPattern?: string | null | undefined;
  tags?: string[] | undefined;
  notifyBefore?: number | null | undefined;
  notificationSent?: boolean | undefined;
  completedAt?: Date | null | undefined;
}

export interface TaskFilter {
  userId: string;
  status?: string | undefined;
  priority?: string | undefined;
  isTimeSensitive?: boolean | undefined;
  startDate?: Date | undefined;
  endDate?: Date | undefined;
  search?: string | undefined;
  tags?: string[] | undefined;
}

export class TaskService {
  /**
   * Create a new task
   */
  async createTask(data: CreateTaskData): Promise<Task> {
    const task = await prisma.task.create({
      data: {
        userId: data.userId,
        title: data.title,
        description: data.description ?? null,
        priority: data.priority ?? 'medium',
        status: data.status ?? 'pending',
        dueDate: data.dueDate ?? null,
        dueTime: data.dueTime ?? null,
        isTimeSensitive: data.isTimeSensitive ?? false,
        isRecurring: data.isRecurring ?? false,
        recurringPattern: data.recurringPattern ?? null,
        tags: data.tags ?? [],
        notifyBefore: data.notifyBefore ?? null,
      },
    });

    // Track event
    await analyticsService.trackEvent({
      userId: task.userId,
      eventType: AnalyticsEventType.TASK_CREATED,
      eventData: { taskId: task.id },
    });

    // Schedule notification if needed
    if (task.isTimeSensitive && task.dueDate && task.dueTime) {
      const scheduledFor = this.combineDateAndTime(task.dueDate, task.dueTime);
        // Default to exact time if notifyBefore is null, or subtract minutes
        const triggerTime = task.notifyBefore 
            ? new Date(scheduledFor.getTime() - task.notifyBefore * 60000)
            : scheduledFor;

      await notificationService.scheduleNotification({
        userId: task.userId,
        type: 'task_reminder',
        title: `Reminder: ${task.title}`,
        body: `Your task "${task.title}" is due at ${task.dueTime}`,
        scheduledFor: triggerTime,
        data: { taskId: task.id },
      });
    }

    return task;
  }

  /**
   * Get all tasks for a user with optional filters
   */
  async getTasks(filter: TaskFilter): Promise<Task[]> {
    const where: Prisma.TaskWhereInput = {
      userId: filter.userId,
    };

    if (filter.status) {
      if (filter.status === 'active') {
        where.status = { not: 'completed' };
      } else {
        where.status = filter.status;
      }
    }

    if (filter.priority) {
      where.priority = filter.priority;
    }

    if (filter.isTimeSensitive !== undefined) {
      where.isTimeSensitive = filter.isTimeSensitive;
    }

    if (filter.startDate || filter.endDate) {
      where.dueDate = {};
      if (filter.startDate) {
        where.dueDate.gte = filter.startDate;
      }
      if (filter.endDate) {
        where.dueDate.lte = filter.endDate;
      }
    }

    if (filter.search) {
      where.OR = [
        { title: { contains: filter.search, mode: 'insensitive' } },
        { description: { contains: filter.search, mode: 'insensitive' } },
      ];
    }

    if (filter.tags && filter.tags.length > 0) {
      where.tags = { hasSome: filter.tags };
    }

    return await prisma.task.findMany({
      where,
      orderBy: [
        { dueDate: 'asc' },
        { priority: 'desc' },
        { createdAt: 'desc' },
      ],
      include: {
        subtasks: true,
      },
    });
  }

  /**
   * Get a single task by ID
   */
  async getTask(id: string, userId: string): Promise<Task | null> {
    return await prisma.task.findFirst({
      where: {
        id,
        userId,
      },
      include: {
        subtasks: {
          orderBy: {
            order: 'asc',
          },
        },
        linkedNotes: true,
      },
    });
  }

  /**
   * Update a task
   */
  async updateTask(id: string, userId: string, data: UpdateTaskData): Promise<Task> {
    // If setting status to completed, set completedAt if not provided
    const isCompleting = data.status === 'completed';
    if (isCompleting && !data.completedAt) {
      data.completedAt = new Date();
    } else if (data.status && data.status !== 'completed') {
      data.completedAt = null;
    }

    // Remove undefined values to satisfy exactOptionalPropertyTypes
    const cleanData: any = {};
    for (const key of Object.keys(data) as (keyof UpdateTaskData)[]) {
      if (data[key] !== undefined) {
        cleanData[key] = data[key];
      }
    }

    const task = await prisma.task.update({
      where: {
        id,
        userId,
      },
      data: cleanData,
    });

    // Track event if completed
    if (isCompleting) {
      await analyticsService.trackEvent({
        userId: task.userId,
        eventType: AnalyticsEventType.TASK_COMPLETED,
        eventData: { taskId: task.id },
      });
    }

    // Handle rescheduling
    if ('dueDate' in cleanData || 'dueTime' in cleanData || 'isTimeSensitive' in cleanData) {
         await notificationService.cancelTaskNotifications(task.id);
         
         if (task.isTimeSensitive && task.dueDate && task.dueTime && task.status !== 'completed') {
             const scheduledFor = this.combineDateAndTime(task.dueDate, task.dueTime);
             const triggerTime = task.notifyBefore 
                ? new Date(scheduledFor.getTime() - task.notifyBefore * 60000)
                : scheduledFor;

             await notificationService.scheduleNotification({
                userId: task.userId,
                type: 'task_reminder',
                title: `Reminder: ${task.title}`,
                body: `Your task "${task.title}" is due at ${task.dueTime}`,
                scheduledFor: triggerTime,
                data: { taskId: task.id },
            });
         }
    }

    return task;
  }

  /**
   * Delete a task
   */
  async deleteTask(id: string, userId: string): Promise<void> {
    await prisma.task.delete({
      where: {
        id,
        userId,
      },
    });

    // Track event
    await analyticsService.trackEvent({
      userId,
      eventType: AnalyticsEventType.TASK_DELETED,
      eventData: { taskId: id },
    });
  }

  /**
   * Bulk delete tasks
   */
  async deleteTasks(ids: string[], userId: string): Promise<void> {
    await prisma.task.deleteMany({
      where: {
        id: { in: ids },
        userId,
      },
    });

    // Track events
    for (const id of ids) {
      await analyticsService.trackEvent({
        userId,
        eventType: AnalyticsEventType.TASK_DELETED,
        eventData: { taskId: id },
      });
    }
  }

  /**
   * Bulk complete tasks
   */
  async completeTasks(ids: string[], userId: string): Promise<void> {
    await prisma.task.updateMany({
      where: {
        id: { in: ids },
        userId,
      },
      data: {
        status: 'completed',
        completedAt: new Date(),
      },
    });

    // Track events
    for (const id of ids) {
      await analyticsService.trackEvent({
        userId,
        eventType: AnalyticsEventType.TASK_COMPLETED,
        eventData: { taskId: id },
      });
    }
  }

  // Subtask methods
  async createSubtask(taskId: string, userId: string, title: string): Promise<Subtask> {
    const task = await this.getTask(taskId, userId);
    if (!task) throw new Error('Task not found');

    const lastSubtask = await prisma.subtask.findFirst({
      where: { taskId },
      orderBy: { order: 'desc' },
    });

    return await prisma.subtask.create({
      data: {
        taskId,
        title,
        order: (lastSubtask?.order ?? -1) + 1,
      },
    });
  }

  async updateSubtask(id: string, userId: string, data: { title?: string; isCompleted?: boolean; order?: number }): Promise<Subtask> {
    const subtask = await prisma.subtask.findUnique({
      where: { id },
      include: { task: true },
    });

    if (!subtask || subtask.task.userId !== userId) {
      throw new Error('Subtask not found or unauthorized');
    }

    return await prisma.subtask.update({
      where: { id },
      data,
    });
  }

  async deleteSubtask(id: string, userId: string): Promise<void> {
    const subtask = await prisma.subtask.findUnique({
      where: { id },
      include: { task: true },
    });

    if (!subtask || subtask.task.userId !== userId) {
      throw new Error('Subtask not found or unauthorized');
    }

    await prisma.subtask.delete({
      where: { id },
    });
  }

  private combineDateAndTime(date: Date, timeStr: string): Date {
      const parts = timeStr.split(':').map(Number);
      const hours = parts[0] ?? 0;
      const minutes = parts[1] ?? 0;
      const result = new Date(date);
      result.setHours(hours, minutes, 0, 0);
      return result;
  }
}

export const taskService = new TaskService();
