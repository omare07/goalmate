// Note Service
// Business logic for note operations

import { prisma } from '../config/database.js';
import { logger } from '../utils/logger.js';
import type { Note, Prisma } from '@prisma/client';
import { analyticsService, AnalyticsEventType } from './analytics.service.js';

export interface CreateNoteInput {
  userId: string;
  title: string;
  content: string;
  tags?: string[] | undefined;
  category?: string | null | undefined;
  isPinned?: boolean | undefined;
  aiSummary?: string | null | undefined;
  aiEntities?: Record<string, unknown> | null | undefined;
  audioUrl?: string | null | undefined;
}

export interface UpdateNoteInput {
  title?: string | undefined;
  content?: string | undefined;
  tags?: string[] | undefined;
  category?: string | null | undefined;
  isPinned?: boolean | undefined;
  isArchived?: boolean | undefined;
  aiSummary?: string | null | undefined;
  aiEntities?: Record<string, unknown> | null | undefined;
}

export interface NoteFilters {
  userId: string;
  search?: string | undefined;
  tags?: string[] | undefined;
  category?: string | undefined;
  isPinned?: boolean | undefined;
  isArchived?: boolean | undefined;
  startDate?: Date | undefined;
  endDate?: Date | undefined;
}

export interface NoteSortOptions {
  sortBy?: 'createdAt' | 'updatedAt' | 'title' | undefined;
  sortOrder?: 'asc' | 'desc' | undefined;
}

/**
 * Create a new note
 */
export async function createNote(input: CreateNoteInput): Promise<Note> {
  logger.info('Creating note', { userId: input.userId, title: input.title });

  const note = await prisma.note.create({
    data: {
      userId: input.userId,
      title: input.title,
      content: input.content,
      tags: input.tags || [],
      category: input.category || null,
      isPinned: input.isPinned || false,
      aiSummary: input.aiSummary || null,
      // @ts-expect-error - Prisma JSON type compatibility issue with exactOptionalPropertyTypes
      aiEntities: input.aiEntities ? (input.aiEntities as Prisma.JsonValue) : null,
      audioUrl: input.audioUrl || null,
    },
  });

  // Track event
  await analyticsService.trackEvent({
    userId: note.userId,
    eventType: AnalyticsEventType.NOTE_CREATED,
    eventData: { noteId: note.id },
  });

  return note;
}

/**
 * Get notes with filters and pagination
 */
export async function getNotes(
  filters: NoteFilters,
  sortOptions: NoteSortOptions = {},
  limit = 50,
  offset = 0
): Promise<Note[]> {
  const { userId, search, tags, category, isPinned, isArchived, startDate, endDate } = filters;
  const { sortBy = 'createdAt', sortOrder = 'desc' } = sortOptions;

  const where: Prisma.NoteWhereInput = {
    userId,
    isArchived: isArchived ?? false,
  };

  // Filter by pinned status
  if (isPinned !== undefined) {
    where.isPinned = isPinned;
  }

  // Filter by category
  if (category) {
    where.category = category;
  }

  // Filter by tags
  if (tags && tags.length > 0) {
    where.tags = {
      hasSome: tags,
    };
  }

  // Filter by date range
  if (startDate || endDate) {
    where.createdAt = {};
    if (startDate) {
      where.createdAt.gte = startDate;
    }
    if (endDate) {
      where.createdAt.lte = endDate;
    }
  }

  // Full-text search
  if (search) {
    where.OR = [
      { title: { contains: search, mode: 'insensitive' } },
      { content: { contains: search, mode: 'insensitive' } },
    ];
  }

  const notes = await prisma.note.findMany({
    where,
    orderBy: { [sortBy]: sortOrder },
    take: limit,
    skip: offset,
    include: {
      linkedTasks: {
        select: {
          id: true,
          title: true,
          status: true,
          dueDate: true,
        },
      },
    },
  });

  return notes;
}

/**
 * Get a single note by ID
 */
export async function getNote(id: string, userId: string): Promise<Note | null> {
  const note = await prisma.note.findFirst({
    where: { id, userId },
    include: {
      linkedTasks: {
        select: {
          id: true,
          title: true,
          description: true,
          status: true,
          priority: true,
          dueDate: true,
          dueTime: true,
        },
      },
    },
  });

  return note;
}

/**
 * Update a note
 */
export async function updateNote(id: string, userId: string, input: UpdateNoteInput): Promise<Note> {
  logger.info('Updating note', { id, userId });

  // Filter out undefined and null values that don't match exactOptionalPropertyTypes
  const updateData: any = {};
  if (input.title !== undefined) updateData.title = input.title;
  if (input.content !== undefined) updateData.content = input.content;
  if (input.tags !== undefined) updateData.tags = input.tags;
  if (input.category !== undefined) updateData.category = input.category;
  if (input.isPinned !== undefined) updateData.isPinned = input.isPinned;
  if (input.isArchived !== undefined) updateData.isArchived = input.isArchived;
  if (input.aiSummary !== undefined) updateData.aiSummary = input.aiSummary;
  if (input.aiEntities !== undefined) {
    // @ts-expect-error - Prisma JSON type compatibility issue
    updateData.aiEntities = input.aiEntities ? (input.aiEntities as Prisma.JsonValue) : null;
  }

  const note = await prisma.note.updateMany({
    where: { id, userId },
    data: updateData,
  });

  if (note.count === 0) {
    throw new Error('Note not found or unauthorized');
  }

  // Fetch and return the updated note
  const updatedNote = await prisma.note.findUnique({
    where: { id },
  });

  if (!updatedNote) {
    throw new Error('Note not found after update');
  }

  // Track event
  await analyticsService.trackEvent({
    userId,
    eventType: AnalyticsEventType.NOTE_UPDATED,
    eventData: { noteId: id },
  });

  return updatedNote;
}

/**
 * Delete a note (hard delete)
 */
export async function deleteNote(id: string, userId: string): Promise<void> {
  logger.info('Deleting note', { id, userId });

  const result = await prisma.note.deleteMany({
    where: { id, userId },
  });

  if (result.count === 0) {
    throw new Error('Note not found or unauthorized');
  }

  // Track event
  await analyticsService.trackEvent({
    userId,
    eventType: AnalyticsEventType.NOTE_DELETED,
    eventData: { noteId: id },
  });
}

/**
 * Archive a note (soft delete)
 */
export async function archiveNote(id: string, userId: string): Promise<Note> {
  return updateNote(id, userId, { isArchived: true });
}

/**
 * Restore an archived note
 */
export async function restoreNote(id: string, userId: string): Promise<Note> {
  return updateNote(id, userId, { isArchived: false });
}

/**
 * Bulk delete notes
 */
export async function deleteNotes(ids: string[], userId: string): Promise<number> {
  logger.info('Bulk deleting notes', { count: ids.length, userId });

  const result = await prisma.note.deleteMany({
    where: {
      id: { in: ids },
      userId,
    },
  });

  // Track events
  for (const id of ids) {
    await analyticsService.trackEvent({
      userId,
      eventType: AnalyticsEventType.NOTE_DELETED,
      eventData: { noteId: id },
    });
  }

  return result.count;
}

/**
 * Bulk archive notes
 */
export async function archiveNotes(ids: string[], userId: string): Promise<number> {
  logger.info('Bulk archiving notes', { count: ids.length, userId });

  const result = await prisma.note.updateMany({
    where: {
      id: { in: ids },
      userId,
    },
    data: {
      isArchived: true,
    },
  });

  return result.count;
}

/**
 * Bulk add tags to notes
 */
export async function bulkTagNotes(ids: string[], userId: string, tagsToAdd: string[]): Promise<number> {
  logger.info('Bulk tagging notes', { count: ids.length, userId, tags: tagsToAdd });

  // Fetch existing notes
  const notes = await prisma.note.findMany({
    where: {
      id: { in: ids },
      userId,
    },
    select: { id: true, tags: true },
  });

  // Update each note with merged tags
  let updatedCount = 0;
  for (const note of notes) {
    const mergedTags = Array.from(new Set([...note.tags, ...tagsToAdd]));
    await prisma.note.update({
      where: { id: note.id },
      data: { tags: mergedTags },
    });
    updatedCount++;
  }

  return updatedCount;
}

/**
 * Search notes with full-text search
 */
export async function searchNotes(
  userId: string,
  query: string,
  limit = 20
): Promise<Note[]> {
  logger.info('Searching notes', { userId, query });

  const notes = await prisma.note.findMany({
    where: {
      userId,
      isArchived: false,
      OR: [
        { title: { contains: query, mode: 'insensitive' } },
        { content: { contains: query, mode: 'insensitive' } },
        { tags: { hasSome: [query] } },
      ],
    },
    orderBy: [
      { isPinned: 'desc' },
      { updatedAt: 'desc' },
    ],
    take: limit,
  });

  return notes;
}

/**
 * Get related notes based on tag similarity
 */
export async function getRelatedNotes(noteId: string, userId: string, limit = 5): Promise<Note[]> {
  // Get the source note
  const sourceNote = await prisma.note.findFirst({
    where: { id: noteId, userId },
  });

  if (!sourceNote) {
    return [];
  }

  // Find notes with overlapping tags
  const relatedNotes = await prisma.note.findMany({
    where: {
      userId,
      id: { not: noteId },
      isArchived: false,
      OR: [
        // Notes with overlapping tags
        sourceNote.tags.length > 0 ? { tags: { hasSome: sourceNote.tags } } : {},
        // Notes in the same category
        sourceNote.category ? { category: sourceNote.category } : {},
      ],
    },
    orderBy: { updatedAt: 'desc' },
    take: limit,
  });

  return relatedNotes;
}

/**
 * Get all unique tags for a user
 */
export async function getUserTags(userId: string): Promise<string[]> {
  const notes = await prisma.note.findMany({
    where: { userId, isArchived: false },
    select: { tags: true },
  });

  const allTags = notes.flatMap((note) => note.tags);
  const uniqueTags = Array.from(new Set(allTags)).sort();

  return uniqueTags;
}

/**
 * Get all unique categories for a user
 */
export async function getUserCategories(userId: string): Promise<string[]> {
  const notes = await prisma.note.findMany({
    where: { userId, isArchived: false, category: { not: null } },
    select: { category: true },
    distinct: ['category'],
  });

  const categories = notes
    .map((note) => note.category)
    .filter((cat): cat is string => cat !== null)
    .sort();

  return categories;
}

/**
 * Get note statistics for a user
 */
export async function getNoteStats(userId: string) {
  const [total, archived, pinned, byCategory] = await Promise.all([
    prisma.note.count({ where: { userId, isArchived: false } }),
    prisma.note.count({ where: { userId, isArchived: true } }),
    prisma.note.count({ where: { userId, isPinned: true, isArchived: false } }),
    prisma.note.groupBy({
      by: ['category'],
      where: { userId, isArchived: false },
      _count: true,
    }),
  ]);

  return {
    total,
    archived,
    pinned,
    byCategory: byCategory.map((item) => ({
      category: item.category || 'uncategorized',
      count: item._count,
    })),
  };
}

export const noteService = {
  createNote,
  getNotes,
  getNote,
  updateNote,
  deleteNote,
  archiveNote,
  restoreNote,
  deleteNotes,
  archiveNotes,
  bulkTagNotes,
  searchNotes,
  getRelatedNotes,
  getUserTags,
  getUserCategories,
  getNoteStats,
};
