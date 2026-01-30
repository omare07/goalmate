import { prisma } from '../config/database.js';
import type { Notification } from '../../prisma/generated/prisma/index.js';
import { notificationQueue } from './notification.worker.js';

export interface CreateNotificationData {
  userId: string;
  type: string;
  title: string;
  body: string;
  scheduledFor: Date;
  data?: Record<string, any>;
}

export class NotificationService {
  /**
   * Schedule a notification
   */
  async scheduleNotification(data: CreateNotificationData): Promise<Notification> {
    const notification = await prisma.notification.create({
      data: {
        userId: data.userId,
        type: data.type,
        title: data.title,
        body: data.body,
        scheduledFor: data.scheduledFor,
        data: data.data ? JSON.parse(JSON.stringify(data.data)) : undefined,
        status: 'pending',
      },
    });

    // Add to BullMQ queue
    const delay = Math.max(0, data.scheduledFor.getTime() - Date.now());
    
    await notificationQueue.add(
      'send-notification',
      {
        notificationId: notification.id,
        userId: notification.userId,
        type: notification.type,
        title: notification.title,
        body: notification.body,
        data: notification.data,
      },
      {
        delay,
        jobId: notification.id, // Use notification ID as job ID for easy cancellation
      }
    );

    return notification;
  }

  /**
   * Cancel a pending notification
   */
  async cancelNotification(notificationId: string): Promise<void> {
    const job = await notificationQueue.getJob(notificationId);
    if (job) {
      await job.remove();
    }

    await prisma.notification.update({
      where: { id: notificationId },
      data: { status: 'cancelled' },
    });
  }

  /**
   * Cancel pending notifications for a specific entity (e.g. task update)
   */
  async cancelTaskNotifications(taskId: string): Promise<void> {
    const pendingNotifications = await prisma.notification.findMany({
      where: {
        status: 'pending',
        type: 'task_reminder',
        data: {
          path: ['taskId'],
          equals: taskId,
        },
      },
    });

    for (const notification of pendingNotifications) {
      await this.cancelNotification(notification.id);
    }
  }
}

export const notificationService = new NotificationService();
