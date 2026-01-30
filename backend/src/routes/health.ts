// Health check routes
// Provides endpoints for monitoring server and dependencies health

import { Router } from 'express';
import type { Request, Response } from 'express';
import type { ApiResponse } from '../types/index.js';

const router = Router();

interface HealthCheckResponse {
  status: 'healthy' | 'degraded' | 'unhealthy';
  timestamp: string;
  uptime: number;
  version: string;
  services: {
    server: 'up' | 'down';
    database: 'up' | 'down' | 'unknown';
    redis: 'up' | 'down' | 'unknown';
  };
}

// Basic health check
router.get('/', (_req: Request, res: Response<ApiResponse<HealthCheckResponse>>) => {
  const response: HealthCheckResponse = {
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    version: process.env['npm_package_version'] ?? '1.0.0',
    services: {
      server: 'up',
      database: 'unknown', // Will be implemented when DB is connected
      redis: 'unknown', // Will be implemented when Redis is connected
    },
  };

  res.json({
    success: true,
    data: response,
  });
});

// Liveness probe for Kubernetes/container orchestration
router.get('/live', (_req: Request, res: Response) => {
  res.status(200).send('OK');
});

// Readiness probe for Kubernetes/container orchestration
router.get('/ready', (_req: Request, res: Response) => {
  // TODO: Check database and Redis connections
  res.status(200).send('OK');
});

export default router;
