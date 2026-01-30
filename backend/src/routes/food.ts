
import { Router } from 'express';
import { authenticate } from '../middleware/auth.js';
import {
  searchFoods,
  getFoodById,
  createCustomFood,
} from '../controllers/food.controller.js';

const router = Router();

// Protect all food routes
router.use(authenticate);

router.get('/search', searchFoods);
router.get('/:id', getFoodById);
router.post('/', createCustomFood);

export default router;
