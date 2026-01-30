import { Router } from 'express';
import healthRoutes from './health.js';
import authRoutes from './auth.js';
import userRoutes from './users.js';
import conversationRoutes from './conversations.js';

import foodRoutes from './food.js';
import mealRoutes from './meals.js';
import goalRoutes from './goals.js';
import taskRoutes from './tasks.js';
import noteRoutes from './notes.js';
import voiceRoutes from './voice.routes.js';
import notificationRoutes from './notifications.js';
import analyticsRoutes from './analytics.js';

const router = Router();

// Health check routes (public)
router.use('/health', healthRoutes);

// Authentication routes (public)
router.use('/auth', authRoutes);

// User routes (protected)
router.use('/users', userRoutes);

// Conversation routes (protected)
router.use('/conversations', conversationRoutes);

// Food Pipeline routes
router.use('/food', foodRoutes);
router.use('/meals', mealRoutes);
router.use('/goals', goalRoutes);

// Task routes
router.use('/tasks', taskRoutes);

// Note routes
router.use('/notes', noteRoutes);

// Voice routes
router.use('/voice', voiceRoutes);

// Notification routes
router.use('/notifications', notificationRoutes);

// Analytics routes
router.use('/analytics', analyticsRoutes);

export default router;
