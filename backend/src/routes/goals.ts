
import { Router } from 'express';
import { authenticate } from '../middleware/auth.js';
import { getGoals, updateGoals, calculateTDEE } from '../controllers/goal.controller.js';

const router = Router();

router.use(authenticate);

router.get('/', getGoals);
router.post('/', updateGoals); // or PUT
router.post('/calculate', calculateTDEE);

export default router;
