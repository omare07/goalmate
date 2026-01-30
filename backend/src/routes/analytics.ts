import { Router } from 'express';
import * as analyticsController from '../controllers/analytics.controller.js';

const router = Router();

/**
 * @route   GET /api/analytics/events
 * @desc    Get raw analytics events
 * @access  Private
 */
router.get('/events', analyticsController.getEvents);

/**
 * @route   POST /api/analytics/track
 * @desc    Track an analytics event
 * @access  Private
 */
router.post('/track', analyticsController.trackEvent);

/**
 * @route   GET /api/analytics/stats
 * @desc    Get user stats and streaks
 * @access  Private
 */
router.get('/stats', analyticsController.getStats);

/**
 * @route   GET /api/analytics/tasks/aggregation
 * @desc    Get task productivity aggregation
 * @access  Private
 */
router.get('/tasks/aggregation', analyticsController.getTaskAggregations);

/**
 * @route   GET /api/analytics/diet/aggregation
 * @desc    Get diet aggregation
 * @access  Private
 */
router.get('/diet/aggregation', analyticsController.getDietAggregations);

/**
 * @route   GET /api/analytics/notes/aggregation
 * @desc    Get note aggregation
 * @access  Private
 */
router.get('/notes/aggregation', analyticsController.getNoteAggregations);

export default router;
