import { Router } from 'express';
import { 
    createTask, 
    getTasks, 
    getTask, 
    updateTask, 
    deleteTask,
    bulkDeleteTasks,
    bulkCompleteTasks,
    createSubtask,
    updateSubtask,
    deleteSubtask
} from '../controllers/task.controller.js';
import { authenticate as requireAuth } from '../middleware/auth.js';


const router = Router();

// Apply auth middleware to all routes
router.use(requireAuth);

// Task CRUD
router.post('/', createTask);
router.get('/', getTasks);
router.get('/:id', getTask);
router.patch('/:id', updateTask);
router.delete('/:id', deleteTask);

// Bulk operations
router.post('/bulk-delete', bulkDeleteTasks);
router.post('/bulk-complete', bulkCompleteTasks);

// Subtasks
router.post('/:id/subtasks', createSubtask);
router.patch('/subtasks/:subtaskId', updateSubtask);
router.delete('/subtasks/:subtaskId', deleteSubtask);

export default router;
