import { Request, Response } from 'express';
import { analyticsService } from '../services/analytics.service.js';
import { prisma } from '../config/database.js';

/**
 * Track a custom analytics event
 */
export const trackEvent = async (req: Request, res: Response) => {
  try {
    const { eventType, eventData } = req.body;
    const userId = req.body.userId || (req as any).user?.id;

    if (!userId) {
      return res.status(401).json({ success: false, error: { message: 'Unauthorized or userId missing' } });
    }

    if (!eventType) {
      return res.status(400).json({ success: false, error: { message: 'eventType is required' } });
    }

    const event = await analyticsService.trackEvent({
      userId,
      eventType,
      eventData: eventData || {},
    });

    return res.status(201).json({ success: true, data: event });
  } catch (error) {
    console.error('Track event error:', error);
    return res.status(500).json({ success: false, error: { message: 'Failed to track event' } });
  }
};

/**
 * Get user stats and streaks
 */
export const getStats = async (req: Request, res: Response) => {
  try {
    const userId = req.query.userId as string || (req as any).user?.id;

    if (!userId) {
      return res.status(401).json({ success: false, error: { message: 'Unauthorized or userId missing' } });
    }

    const streak = await analyticsService.calculateStreak(userId);
    
    return res.json({
      success: true,
      data: {
        streak,
      },
    });
  } catch (error) {
    console.error('Get stats error:', error);
    return res.status(500).json({ success: false, error: { message: 'Failed to get stats' } });
  }
};

/**
 * Get task productivity aggregation (e.g., for charts)
 */
export const getTaskAggregations = async (req: Request, res: Response) => {
  try {
    const userId = req.query.userId as string || (req as any).user?.id;
    const startDate = req.query.startDate as string;
    const endDate = req.query.endDate as string;

    if (!userId) {
      return res.status(401).json({ success: false, error: { message: 'Unauthorized or userId missing' } });
    }

    if (!startDate || !endDate) {
      return res.status(400).json({ success: false, error: { message: 'startDate and endDate are required (YYYY-MM-DD)' } });
    }

    const stats = await analyticsService.getProductivityStats(userId, startDate, endDate);
    
    return res.json({
      success: true,
      data: stats
    });
  } catch (error) {
    console.error('Get task aggregations error:', error);
    return res.status(500).json({ success: false, error: { message: 'Failed to get task aggregations' } });
  }
};

/**
 * Get diet aggregation
 */
export const getDietAggregations = async (req: Request, res: Response) => {
    try {
      const userId = req.query.userId as string || (req as any).user?.id;
      const startDate = req.query.startDate as string;
      const endDate = req.query.endDate as string;
  
      if (!userId) {
        return res.status(401).json({ success: false, error: { message: 'Unauthorized or userId missing' } });
      }
  
      if (!startDate || !endDate) {
        return res.status(400).json({ success: false, error: { message: 'startDate and endDate are required (YYYY-MM-DD)' } });
      }
  
      const stats = await analyticsService.getDietStats(userId, startDate, endDate);
      
      return res.json({
        success: true,
        data: stats
      });
    } catch (error) {
      console.error('Get diet aggregations error:', error);
      return res.status(500).json({ success: false, error: { message: 'Failed to get diet aggregations' } });
    }
};

/**
 * Get note aggregation
 */
export const getNoteAggregations = async (req: Request, res: Response) => {
    try {
      const userId = req.query.userId as string || (req as any).user?.id;
      const startDate = req.query.startDate as string;
      const endDate = req.query.endDate as string;
  
      if (!userId) {
        return res.status(401).json({ success: false, error: { message: 'Unauthorized or userId missing' } });
      }
  
      if (!startDate || !endDate) {
        return res.status(400).json({ success: false, error: { message: 'startDate and endDate are required (YYYY-MM-DD)' } });
      }
  
      const stats = await analyticsService.getNoteStats(userId, startDate, endDate);
      
      return res.json({
        success: true,
        data: stats
      });
    } catch (error) {
      console.error('Get note aggregations error:', error);
      return res.status(500).json({ success: false, error: { message: 'Failed to get note aggregations' } });
    }
};

/**
 * Get raw analytics events for history view
 */
export const getEvents = async (req: Request, res: Response) => {
    try {
      const userId = req.query.userId as string || (req as any).user?.id;
      const { eventType, limit = 50, offset = 0 } = req.query;
  
      if (!userId) {
        return res.status(401).json({ success: false, error: { message: 'Unauthorized or userId missing' } });
      }
  
      const where: any = { userId };
      if (eventType) {
        where.eventType = eventType;
      }
  
      const events = await prisma.analyticsEvent.findMany({
        where,
        orderBy: { occurredAt: 'desc' },
        take: Number(limit),
        skip: Number(offset),
      });
  
      return res.json({
        success: true,
        data: events
      });
    } catch (error) {
      console.error('Get events error:', error);
      return res.status(500).json({ success: false, error: { message: 'Failed to get events' } });
    }
};
