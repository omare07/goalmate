import type { Request, Response, NextFunction } from 'express';
import { prisma } from '../config/database.js';

export class NotificationController {
  /**
   * Get all notifications for current user
   */
  async getNotifications(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.id;
      const { status, limit = 20, offset = 0 } = req.query;

      const notifications = await prisma.notification.findMany({
        where: {
          userId,
          ...(status ? { status: status as string } : {}),
        },
        orderBy: {
          createdAt: 'desc',
        },
        take: Number(limit),
        skip: Number(offset),
      });

      const total = await prisma.notification.count({
        where: {
          userId,
          ...(status ? { status: status as string } : {}),
        },
      });

      res.json({
        success: true,
        data: {
          notifications,
          pagination: {
            total,
            limit: Number(limit),
            offset: Number(offset),
          },
        },
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * Mark notification as read
   */
  async markAsRead(req: Request, res: Response, next: NextFunction) {
    try {
      const { id } = req.params;
      const userId = req.user!.id;

      const notification = await prisma.notification.update({
        where: {
          id: id as string,
          userId: userId as string,
        },
        data: {
          readAt: new Date(),
          status: 'read',
        },
      });

      res.json({
        success: true,
        data: { notification },
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * Mark all as read
   */
  async markAllAsRead(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.id;

      await prisma.notification.updateMany({
        where: {
          userId,
          status: 'sent',
          readAt: null,
        },
        data: {
          readAt: new Date(),
          status: 'read',
        },
      });

      res.json({
        success: true,
        message: 'All notifications marked as read',
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * Delete a notification
   */
  async deleteNotification(req: Request, res: Response, next: NextFunction) {
    try {
      const { id } = req.params;
      const userId = req.user!.id;

      await prisma.notification.delete({
        where: {
          id: id as string,
          userId: userId as string,
        },
      });

      res.json({
        success: true,
        message: 'Notification deleted',
      });
    } catch (error) {
      next(error);
    }
  }
}

export const notificationController = new NotificationController();
