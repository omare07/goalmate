// Redis configuration module
// Handles Redis client initialization for caching and job queues

import { Redis } from 'ioredis';
import { config } from './env.js';

// Create Redis client with retry strategy
export function createRedisClient(): Redis {
  const client = new Redis(config.REDIS_URL, {
    maxRetriesPerRequest: null, // Required for BullMQ
    enableReadyCheck: true,
    retryStrategy: (times) => {
      if (times > 10) {
        console.error('Redis: Max retry attempts reached');
        return null; // Stop retrying
      }
      const delay = Math.min(times * 100, 3000);
      console.log(`Redis: Retrying connection in ${delay}ms...`);
      return delay;
    },
    reconnectOnError: (err) => {
      const targetError = 'READONLY';
      if (err.message.includes(targetError)) {
        // Only reconnect when the error contains "READONLY"
        return true;
      }
      return false;
    },
  });

  client.on('connect', () => {
    console.log('Redis: Connected successfully');
  });

  client.on('error', (err) => {
    console.error('Redis: Connection error:', err.message);
  });

  client.on('ready', () => {
    console.log('Redis: Ready to accept commands');
  });

  return client;
}

// Singleton Redis client
let redisClient: Redis | null = null;

export function getRedisClient(): Redis {
  if (!redisClient) {
    redisClient = createRedisClient();
  }
  return redisClient;
}

export async function disconnectRedis(): Promise<void> {
  if (redisClient) {
    await redisClient.quit();
    redisClient = null;
    console.log('Redis: Disconnected');
  }
}

export default getRedisClient;
