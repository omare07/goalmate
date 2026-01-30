// Database configuration module
// Handles Prisma client initialization and connection management

import { PrismaClient } from '../../prisma/generated/prisma/index.js';
import { config } from './env.js';

// Global Prisma client for connection reuse in development
const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

function createPrismaClient(): PrismaClient {
  return new PrismaClient({
    log:
      config.NODE_ENV === 'development'
        ? ['query', 'error', 'warn']
        : ['error'],
  });
}

// Use existing connection in development to prevent connection exhaustion
export const prisma = globalForPrisma.prisma ?? createPrismaClient();

if (config.NODE_ENV !== 'production') {
  globalForPrisma.prisma = prisma;
}

// Graceful shutdown handler
export async function disconnectDatabase(): Promise<void> {
  await prisma.$disconnect();
}

export default prisma;

