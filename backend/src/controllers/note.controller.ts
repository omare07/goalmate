import type { Request, Response, NextFunction } from 'express';
import { noteService } from '../services/note.service.js';
import { z } from 'zod';

// Input validation schemas
const createNoteSchema = z.object({
  title: z.string().min(1),
  content: z.string().min(1),
  tags: z.array(z.string()).optional(),
  category: z.string().nullable().optional(),
  isPinned: z.boolean().optional(),
  aiSummary: z.string().nullable().optional(),
  aiEntities: z.record(z.string(), z.unknown()).nullable().optional(),
  audioUrl: z.string().url().nullable().optional(),
});

const updateNoteSchema = z.object({
  title: z.string().min(1).optional(),
  content: z.string().min(1).optional(),
  tags: z.array(z.string()).optional(),
  category: z.string().nullable().optional(),
  isPinned: z.boolean().optional(),
  isArchived: z.boolean().optional(),
  aiSummary: z.string().nullable().optional(),
  aiEntities: z.record(z.string(), z.unknown()).nullable().optional(),
});

const noteFilterSchema = z.object({
  search: z.string().optional(),
  tags: z.string().transform((val) => val.split(',')).optional(),
  category: z.string().optional(),
  isPinned: z.string().transform((val) => val === 'true').optional(),
  isArchived: z.string().transform((val) => val === 'true').optional(),
  startDate: z.string().transform((str) => new Date(str)).optional(),
  endDate: z.string().transform((str) => new Date(str)).optional(),
  sortBy: z.enum(['createdAt', 'updatedAt', 'title']).optional(),
  sortOrder: z.enum(['asc', 'desc']).optional(),
  limit: z.string().transform((val) => parseInt(val, 10)).optional(),
  offset: z.string().transform((val) => parseInt(val, 10)).optional(),
});

const bulkIdsSchema = z.object({
  ids: z.array(z.string()),
});

const bulkTagSchema = z.object({
  ids: z.array(z.string()),
  tags: z.array(z.string()),
});

/**
 * Create a new note
 */
export async function createNote(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const validatedData = createNoteSchema.parse(req.body);

    const note = await noteService.createNote({
      userId,
      ...validatedData,
    });

    res.status(201).json({
      success: true,
      data: note,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get all notes with filters
 */
export async function getNotes(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const filters = noteFilterSchema.parse(req.query);
    const { sortBy, sortOrder, limit, offset, ...noteFilters } = filters;

    const notes = await noteService.getNotes(
      { userId, ...noteFilters },
      { sortBy, sortOrder },
      limit,
      offset
    );

    res.json({
      success: true,
      data: notes,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get a single note by ID
 */
export async function getNote(req: Request, res: Response, next: NextFunction): Promise<void> {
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

    const note = await noteService.getNote(id, userId);

    if (!note) {
      res.status(404).json({
        success: false,
        error: { message: 'Note not found', code: 'NOT_FOUND' },
      });
      return;
    }

    res.json({
      success: true,
      data: note,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Update a note
 */
export async function updateNote(req: Request, res: Response, next: NextFunction): Promise<void> {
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

    const validatedData = updateNoteSchema.parse(req.body);

    const note = await noteService.updateNote(id, userId, validatedData);

    res.json({
      success: true,
      data: note,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Delete a note
 */
export async function deleteNote(req: Request, res: Response, next: NextFunction): Promise<void> {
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

    await noteService.deleteNote(id, userId);

    res.json({
      success: true,
      data: { message: 'Note deleted successfully' },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Archive a note
 */
export async function archiveNote(req: Request, res: Response, next: NextFunction): Promise<void> {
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

    const note = await noteService.archiveNote(id, userId);

    res.json({
      success: true,
      data: note,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Restore an archived note
 */
export async function restoreNote(req: Request, res: Response, next: NextFunction): Promise<void> {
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

    const note = await noteService.restoreNote(id, userId);

    res.json({
      success: true,
      data: note,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Bulk delete notes
 */
export async function bulkDeleteNotes(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const { ids } = bulkIdsSchema.parse(req.body);

    const count = await noteService.deleteNotes(ids, userId);

    res.json({
      success: true,
      data: { message: `${count} note(s) deleted successfully`, count },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Bulk archive notes
 */
export async function bulkArchiveNotes(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const { ids } = bulkIdsSchema.parse(req.body);

    const count = await noteService.archiveNotes(ids, userId);

    res.json({
      success: true,
      data: { message: `${count} note(s) archived successfully`, count },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Bulk tag notes
 */
export async function bulkTagNotes(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const { ids, tags } = bulkTagSchema.parse(req.body);

    const count = await noteService.bulkTagNotes(ids, userId, tags);

    res.json({
      success: true,
      data: { message: `${count} note(s) tagged successfully`, count },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Search notes
 */
export async function searchNotes(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const query = typeof req.query.q === 'string' ? req.query.q : '';
    if (!query) {
      res.status(400).json({ success: false, error: { message: 'Search query required', code: 'INVALID_INPUT' } });
      return;
    }

    const limit = req.query.limit ? parseInt(req.query.limit as string, 10) : 20;

    const notes = await noteService.searchNotes(userId, query, limit);

    res.json({
      success: true,
      data: notes,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get related notes
 */
export async function getRelatedNotes(req: Request, res: Response, next: NextFunction): Promise<void> {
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

    const limit = req.query.limit ? parseInt(req.query.limit as string, 10) : 5;

    const notes = await noteService.getRelatedNotes(id, userId, limit);

    res.json({
      success: true,
      data: notes,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get user tags
 */
export async function getUserTags(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const tags = await noteService.getUserTags(userId);

    res.json({
      success: true,
      data: tags,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get user categories
 */
export async function getUserCategories(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const categories = await noteService.getUserCategories(userId);

    res.json({
      success: true,
      data: categories,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get note statistics
 */
export async function getNoteStats(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const stats = await noteService.getNoteStats(userId);

    res.json({
      success: true,
      data: stats,
    });
  } catch (error) {
    next(error);
  }
}
