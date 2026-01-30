
import { Router } from 'express';
import { authenticate } from '../middleware/auth.js';
import { logMeal, getMeals, getDailyTotals } from '../controllers/meal.controller.js';

const router = Router();

router.use(authenticate);

router.post('/', logMeal);
router.get('/', getMeals);
router.get('/daily-totals', getDailyTotals);

export default router;
