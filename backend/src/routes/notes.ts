import { Router } from 'express';
import * as noteController from '../controllers/note.controller.js';
import { authenticate } from '../middleware/auth.js';

const router = Router();

// All routes require authentication
router.use(authenticate);

// Note CRUD operations
router.post('/', noteController.createNote);
router.get('/', noteController.getNotes);
router.get('/search', noteController.searchNotes);
router.get('/tags', noteController.getUserTags);
router.get('/categories', noteController.getUserCategories);
router.get('/stats', noteController.getNoteStats);
router.get('/:id', noteController.getNote);
router.put('/:id', noteController.updateNote);
router.delete('/:id', noteController.deleteNote);

// Note actions
router.post('/:id/archive', noteController.archiveNote);
router.post('/:id/restore', noteController.restoreNote);
router.get('/:id/related', noteController.getRelatedNotes);

// Bulk operations
router.post('/bulk/delete', noteController.bulkDeleteNotes);
router.post('/bulk/archive', noteController.bulkArchiveNotes);
router.post('/bulk/tag', noteController.bulkTagNotes);

export default router;
