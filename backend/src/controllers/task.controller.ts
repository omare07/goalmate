import type { Request, Response, NextFunction } from 'express';
import { taskService } from '../services/task.service.js';
import { z } from 'zod';

// Input validation schemas
const createTaskSchema = z.object({
  title: z.string().min(1),
  description: z.string().optional().nullable(),
  priority: z.enum(['low', 'medium', 'high']).optional(),
  status: z.enum(['pending', 'in_progress', 'completed']).optional(),
  dueDate: z.string().transform(str => new Date(str)).optional().nullable(),
  dueTime: z.string().regex(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/).optional().nullable(),
  isTimeSensitive: z.boolean().optional(),
  isRecurring: z.boolean().optional(),
  recurringPattern: z.string().optional().nullable(),
  tags: z.array(z.string()).optional(),
  notifyBefore: z.number().int().optional().nullable(),
});

const updateTaskSchema = createTaskSchema.partial().extend({
  completedAt: z.string().transform(str => new Date(str)).optional().nullable(),
  notificationSent: z.boolean().optional(),
});

const taskFilterSchema = z.object({
  status: z.string().optional(),
  priority: z.string().optional(),
  isTimeSensitive: z.string().transform(val => val === 'true').optional(),
  startDate: z.string().transform(str => new Date(str)).optional(),
  endDate: z.string().transform(str => new Date(str)).optional(),
  search: z.string().optional(),
  tags: z.string().transform(val => val.split(',')).optional(),
});

export async function createTask(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const validatedData = createTaskSchema.parse(req.body);

    const task = await taskService.createTask({
      userId,
      ...validatedData,
    });

    res.status(201).json({
      success: true,
      data: task,
    });
  } catch (error) {
    next(error);
  }
}

export async function getTasks(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const filters = taskFilterSchema.parse(req.query);

    const tasks = await taskService.getTasks({
      userId,
      ...filters,
    });

    res.json({
      success: true,
      data: tasks,
    });
  } catch (error) {
    next(error);
  }
}

export async function getTask(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const id = typeof req.params.id === 'string' ? req.params.id : '';
    if (!id) {
        res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
        return;
    }

    const task = await taskService.getTask(id, userId);

    if (!task) {
      res.status(404).json({
        success: false,
        error: { message: 'Task not found', code: 'NOT_FOUND' },
      });
      return;
    }

    res.json({
      success: true,
      data: task,
    });
  } catch (error) {
    next(error);
  }
}

export async function updateTask(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const id = typeof req.params.id === 'string' ? req.params.id : '';
    if (!id) {
        res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
        return;
    }
    const validatedData = updateTaskSchema.parse(req.body);

    const task = await taskService.updateTask(id, userId, validatedData);

    res.json({
      success: true,
      data: task,
    });
  } catch (error) {
    // If record not found or unauthorized, prisma throws error, but we might want to catch it specifically
    // For now letting global error handler deal with it or assuming service handles permission check mainly by where clause
    next(error);
  }
}

export async function deleteTask(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const id = typeof req.params.id === 'string' ? req.params.id : '';
    if (!id) {
        res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
        return;
    }

    await taskService.deleteTask(id, userId);

    res.json({
      success: true,
      data: { message: 'Task deleted successfully' },
    });
  } catch (error) {
    next(error);
  }
}

export async function bulkDeleteTasks(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
        const userId = req.user?.id;
        if (!userId) {
            res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
            return;
        }

        const { ids } = req.body;
        if (!Array.isArray(ids)) {
             res.status(400).json({ success: false, error: { message: 'Invalid IDs', code: 'INVALID_INPUT' } });
             return;
        }

        await taskService.deleteTasks(ids, userId);

        res.json({
            success: true,
            data: { message: 'Tasks deleted successfully' },
        });

    } catch (error) {
        next(error);
    }
}

export async function bulkCompleteTasks(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
        const userId = req.user?.id;
        if (!userId) {
            res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
            return;
        }

        const { ids } = req.body;
        if (!Array.isArray(ids)) {
             res.status(400).json({ success: false, error: { message: 'Invalid IDs', code: 'INVALID_INPUT' } });
             return;
        }

        await taskService.completeTasks(ids, userId);

        res.json({
            success: true,
            data: { message: 'Tasks completed successfully' },
        });

    } catch (error) {
        next(error);
    }
}


// Subtasks

export async function createSubtask(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
        const userId = req.user?.id;
        if (!userId) {
            res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
            return;
        }

        const id = typeof req.params.id === 'string' ? req.params.id : ''; // task id
        if (!id) {
             res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
             return;
        }

        const { title } = req.body;

        if (!title) {
             res.status(400).json({ success: false, error: { message: 'Title required', code: 'INVALID_INPUT' } });
             return;
        }

        const subtask = await taskService.createSubtask(id, userId, title);

        res.status(201).json({
            success: true,
            data: subtask,
        });

    } catch (error) {
        next(error);
    }
}

export async function updateSubtask(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
        const userId = req.user?.id;
        if (!userId) {
            res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
            return;
        }

        const subtaskId = typeof req.params.subtaskId === 'string' ? req.params.subtaskId : '';
        if (!subtaskId) {
             res.status(400).json({ success: false, error: { message: 'Invalid Subtask ID', code: 'INVALID_INPUT' } });
             return;
        }
        const data = req.body;

        const subtask = await taskService.updateSubtask(subtaskId, userId, data);

        res.json({
            success: true,
            data: subtask,
        });

    } catch (error) {
        next(error);
    }
}

export async function deleteSubtask(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
        const userId = req.user?.id;
        if (!userId) {
            res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
            return;
        }

        const subtaskId = typeof req.params.subtaskId === 'string' ? req.params.subtaskId : '';
        if (!subtaskId) {
             res.status(400).json({ success: false, error: { message: 'Invalid Subtask ID', code: 'INVALID_INPUT' } });
             return;
        }

        await taskService.deleteSubtask(subtaskId, userId);

        res.json({
            success: true,
            data: { message: 'Subtask deleted successfully' },
        });

    } catch (error) {
        next(error);
    }
}
