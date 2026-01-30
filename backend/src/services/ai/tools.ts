// AI Tool Execution Handlers
// Executes tool calls from AI and interacts with database

import { prisma } from '../../config/database.js';
import type { AIToolCall } from './types.js';
import { logger } from '../../utils/logger.js';

export interface ToolExecutionResult {
  success: boolean;
  data?: unknown;
  error?: string;
}

/**
 * Execute a tool call from the AI
 */
export async function executeTool(toolCall: AIToolCall, userId: string): Promise<ToolExecutionResult> {
  logger.info(`Executing tool: ${toolCall.name}`, { toolCall, userId });

  try {
    switch (toolCall.name) {
      case 'create_note':
        return await createNote(toolCall.arguments, userId);
      case 'create_task':
        return await createTask(toolCall.arguments, userId);
      case 'log_food':
        return await logFood(toolCall.arguments, userId);
      case 'set_reminder':
        return await setReminder(toolCall.arguments, userId);
      default:
        return {
          success: false,
          error: `Unknown tool: ${toolCall.name}`,
        };
    }
  } catch (error) {
    logger.error(`Tool execution error: ${toolCall.name}`, { error, toolCall, userId });
    return {
      success: false,
      error: error instanceof Error ? error.message : 'Unknown error',
    };
  }
}

/**
 * Create a note with AI enhancements
 */
async function createNote(args: Record<string, unknown>, userId: string): Promise<ToolExecutionResult> {
  const { title, content, tags, category, enhanceWithAI } = args;

  if (!title || typeof title !== 'string') {
    return { success: false, error: 'Title is required and must be a string' };
  }

  if (!content || typeof content !== 'string') {
    return { success: false, error: 'Content is required and must be a string' };
  }

  // Use AI enhancement if requested (default true)
  const shouldEnhance = enhanceWithAI !== false;
  let aiSummary: string | null = null;
  let aiEntities: Record<string, unknown> | null = null;
  let aiCategory: string | null = null;
  let aiTags: string[] = [];

  if (shouldEnhance) {
    try {
      // Dynamically import the AI service
      const { noteAIService } = await import('../note-ai.service.js');
      
      // Generate AI enhancements
      const [summary, entities, autoCategory, autoTags] = await Promise.all([
        noteAIService.summarizeNote(content),
        noteAIService.extractEntities(content),
        category ? Promise.resolve(null) : noteAIService.categorizeNote(title, content),
        tags && Array.isArray(tags) && tags.length > 0 
          ? Promise.resolve([]) 
          : noteAIService.generateTags(content),
      ]);

      aiSummary = summary;
      aiEntities = entities;
      aiCategory = autoCategory;
      aiTags = autoTags;
    } catch (error) {
      logger.warn('AI enhancement failed, creating note without enhancements', { error });
    }
  }

  // Merge user-provided and AI-generated data
  const finalCategory = (typeof category === 'string' ? category : aiCategory) || null;
  const finalTags = Array.isArray(tags) && tags.length > 0 
    ? (tags as string[]) 
    : aiTags;

  const note = await prisma.note.create({
    data: {
      userId,
      title,
      content,
      tags: finalTags,
      category: finalCategory,
      aiSummary,
      aiEntities: aiEntities as any, // Type assertion for Prisma JSON field
    },
  });

  return {
    success: true,
    data: {
      id: note.id,
      title: note.title,
      category: note.category,
      tags: note.tags,
      aiEnhanced: shouldEnhance,
      message: 'Note created successfully',
    },
  };
}

/**
 * Create a task
 */
async function createTask(args: Record<string, unknown>, userId: string): Promise<ToolExecutionResult> {
  const { title, description, dueDate, dueTime, priority, isTimeSensitive, tags } = args;

  if (!title || typeof title !== 'string') {
    return { success: false, error: 'Title is required and must be a string' };
  }

  const task = await prisma.task.create({
    data: {
      userId,
      title,
      description: typeof description === 'string' ? description : null,
      dueDate: typeof dueDate === 'string' ? new Date(dueDate) : null,
      dueTime: typeof dueTime === 'string' ? dueTime : null,
      priority: typeof priority === 'string' ? priority : 'medium',
      isTimeSensitive: typeof isTimeSensitive === 'boolean' ? isTimeSensitive : false,
      tags: Array.isArray(tags) ? (tags as string[]) : [],
    },
  });

  return {
    success: true,
    data: {
      id: task.id,
      title: task.title,
      dueDate: task.dueDate,
      message: 'Task created successfully',
    },
  };
}

/**
 * Log food intake
 */
async function logFood(args: Record<string, unknown>, userId: string): Promise<ToolExecutionResult> {
  const { mealType, foods, notes } = args;

  if (!mealType || typeof mealType !== 'string') {
    return { success: false, error: 'Meal type is required' };
  }

  if (!Array.isArray(foods) || foods.length === 0) {
    return { success: false, error: 'At least one food item is required' };
  }

  // Create meal log
  const mealLog = await prisma.mealLog.create({
    data: {
      userId,
      mealType,
      notes: typeof notes === 'string' ? notes : null,
      originalInput: JSON.stringify(foods),
    },
  });

  // For now, we'll create a simple log
  // In Phase 5, we'll implement proper food lookup and nutrition calculation
  const foodNames = foods.map((f) => {
    const food = f as Record<string, unknown>;
    return `${food.quantity} ${food.unit} ${food.name}`;
  });

  return {
    success: true,
    data: {
      id: mealLog.id,
      mealType: mealLog.mealType,
      foods: foodNames,
      message: `Logged ${foods.length} food item(s) for ${mealType}`,
    },
  };
}

/**
 * Set a reminder
 */
async function setReminder(args: Record<string, unknown>, userId: string): Promise<ToolExecutionResult> {
  const { title, scheduledFor, body } = args;

  if (!title || typeof title !== 'string') {
    return { success: false, error: 'Title is required' };
  }

  if (!scheduledFor || typeof scheduledFor !== 'string') {
    return { success: false, error: 'Scheduled time is required' };
  }

  const notification = await prisma.notification.create({
    data: {
      userId,
      type: 'reminder',
      title,
      body: typeof body === 'string' ? body : title,
      scheduledFor: new Date(scheduledFor),
    },
  });

  return {
    success: true,
    data: {
      id: notification.id,
      title: notification.title,
      scheduledFor: notification.scheduledFor,
      message: 'Reminder set successfully',
    },
  };
}

/**
 * Execute multiple tools in sequence
 */
export async function executeTools(
  toolCalls: AIToolCall[],
  userId: string
): Promise<ToolExecutionResult[]> {
  const results: ToolExecutionResult[] = [];

  for (const toolCall of toolCalls) {
    const result = await executeTool(toolCall, userId);
    results.push(result);
  }

  return results;
}
