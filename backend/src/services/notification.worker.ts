import { Queue, Worker, Job } from 'bullmq';
import { getRedisClient } from '../config/redis.js';
import { prisma } from '../config/database.js';

const REDIS_CONNECTION = getRedisClient();
const NOTIFICATION_QUEUE_NAME = 'notifications';

export const notificationQueue = new Queue(NOTIFICATION_QUEUE_NAME, {
  connection: REDIS_CONNECTION,
  defaultJobOptions: {
    attempts: 3,
    backoff: {
      type: 'exponential',
      delay: 1000,
    },
    removeOnComplete: true,
  },
});

export interface NotificationJobData {
  notificationId: string;
  userId: string;
  type: string;
  title: string;
  body: string;
  data?: any;
}

export const notificationWorker = new Worker(
  NOTIFICATION_QUEUE_NAME,
  async (job: Job<NotificationJobData>) => {
    const { notificationId, userId, title, body } = job.data;
    
    console.log(`Processing notification job ${job.id} for user ${userId}: ${title} - ${body}`);

    try {
      // In a real app, this is where we'd call FCM or APNs
      // For now, we simulate the delivery and update the DB
      
      await prisma.notification.update({
        where: { id: notificationId },
        data: {
          status: 'sent',
          sentAt: new Date(),
        },
      });

      console.log(`Successfully "sent" notification ${notificationId}`);
    } catch (error) {
      console.error(`Failed to process notification ${notificationId}:`, error);
      throw error; // Re-throw to trigger BullMQ retry
    }
  },
  { connection: REDIS_CONNECTION }
);

notificationWorker.on('completed', (job) => {
  console.log(`Notification job ${job.id} completed`);
});

notificationWorker.on('failed', (job, err) => {
  console.error(`Notification job ${job?.id} failed with error:`, err);
});
