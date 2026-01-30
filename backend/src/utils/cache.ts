// Cache Utility Functions
// Provides Redis caching helpers with automatic serialization

import { redis as getRedis } from '../config/index.js';

const redis = getRedis();

export interface CacheOptions {
  ttl?: number; // Time to live in seconds
}

/**
 * Cache key prefix for namespacing
 */
const KEY_PREFIX = 'goalmate:';

/**
 * Build cache key with prefix
 */
function buildKey(key: string): string {
  return `${KEY_PREFIX}${key}`;
}

/**
 * Set a value in cache
 */
export async function cacheSet<T>(
  key: string,
  value: T,
  options: CacheOptions = {}
): Promise<void> {
  const fullKey = buildKey(key);
  const serialized = JSON.stringify(value);

  if (options.ttl) {
    await redis.setex(fullKey, options.ttl, serialized);
  } else {
    await redis.set(fullKey, serialized);
  }
}

/**
 * Get a value from cache
 */
export async function cacheGet<T>(key: string): Promise<T | null> {
  const fullKey = buildKey(key);
  const value = await redis.get(fullKey);

  if (!value) {
    return null;
  }

  try {
    return JSON.parse(value) as T;
  } catch (error) {
    console.error(`Failed to parse cache value for key ${key}:`, error);
    return null;
  }
}

/**
 * Delete a value from cache
 */
export async function cacheDelete(key: string): Promise<void> {
  const fullKey = buildKey(key);
  await redis.del(fullKey);
}

/**
 * Delete multiple values from cache
 */
export async function cacheDeleteMany(keys: string[]): Promise<void> {
  if (keys.length === 0) return;

  const fullKeys = keys.map((key) => buildKey(key));
  await redis.del(...fullKeys);
}

/**
 * Delete all keys matching a pattern
 */
export async function cacheDeletePattern(pattern: string): Promise<void> {
  const fullPattern = buildKey(pattern);
  const keys = await redis.keys(fullPattern);

  if (keys.length > 0) {
    await redis.del(...keys);
  }
}

/**
 * Check if a key exists in cache
 */
export async function cacheExists(key: string): Promise<boolean> {
  const fullKey = buildKey(key);
  const exists = await redis.exists(fullKey);
  return exists === 1;
}

/**
 * Set expiration time on a key
 */
export async function cacheExpire(key: string, ttl: number): Promise<void> {
  const fullKey = buildKey(key);
  await redis.expire(fullKey, ttl);
}

/**
 * Increment a numeric value in cache
 */
export async function cacheIncrement(key: string, amount: number = 1): Promise<number> {
  const fullKey = buildKey(key);
  return await redis.incrby(fullKey, amount);
}

/**
 * Cache with automatic refresh
 * Fetches from cache or calls getter function if not found
 */
export async function cacheWithRefresh<T>(
  key: string,
  getter: () => Promise<T>,
  options: CacheOptions = {}
): Promise<T> {
  // Try to get from cache first
  const cached = await cacheGet<T>(key);
  if (cached !== null) {
    return cached;
  }

  // If not in cache, fetch and store
  const value = await getter();
  await cacheSet(key, value, options);
  return value;
}

/**
 * Common cache key builders
 */
export const CacheKeys = {
  user: (userId: string) => `user:${userId}`,
  userPreferences: (userId: string) => `user:${userId}:preferences`,
  conversation: (conversationId: string) => `conversation:${conversationId}`,
  foodItem: (foodItemId: string) => `food:${foodItemId}`,
  userTasks: (userId: string, filter: string) => `tasks:${userId}:${filter}`,
  dailyNutrition: (userId: string, date: string) => `nutrition:${userId}:${date}`,
};

/**
 * Common cache TTLs (in seconds)
 */
export const CacheTTL = {
  SHORT: 60, // 1 minute
  MEDIUM: 300, // 5 minutes
  LONG: 3600, // 1 hour
  DAY: 86400, // 24 hours
};
