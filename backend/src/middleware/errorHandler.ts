// Error handling middleware
// Provides centralized error handling with proper error responses

import type { Request, Response, NextFunction } from 'express';
import { config } from '../config/index.js';

// Custom application error class
export class AppError extends Error {
  public readonly statusCode: number;
  public readonly isOperational: boolean;
  public readonly code: string | undefined;

  constructor(message: string, statusCode: number, code?: string) {
    super(message);
    this.statusCode = statusCode;
    this.isOperational = true;
    this.code = code;
    Object.setPrototypeOf(this, AppError.prototype);
    Error.captureStackTrace(this, this.constructor);
  }
}

// Common error factory functions
export const createNotFoundError = (resource: string): AppError =>
  new AppError(`${resource} not found`, 404, 'NOT_FOUND');

export const createValidationError = (message: string): AppError =>
  new AppError(message, 400, 'VALIDATION_ERROR');

export const createUnauthorizedError = (message = 'Unauthorized'): AppError =>
  new AppError(message, 401, 'UNAUTHORIZED');

export const createForbiddenError = (message = 'Forbidden'): AppError =>
  new AppError(message, 403, 'FORBIDDEN');

// Error response format
interface ErrorResponse {
  success: false;
  error: {
    message: string;
    code?: string;
    stack?: string;
  };
}

// Error handler middleware
export function errorHandler(
  err: Error | AppError,
  _req: Request,
  res: Response,
  _next: NextFunction
): void {
  // Default error values
  let statusCode = 500;
  let message = 'Internal Server Error';
  let code = 'INTERNAL_ERROR';

  // Handle known application errors
  if (err instanceof AppError) {
    statusCode = err.statusCode;
    message = err.message;
    code = err.code ?? 'INTERNAL_ERROR';
  }

  // Log error for debugging
  if (config.NODE_ENV === 'development') {
    console.error('Error:', {
      message: err.message,
      stack: err.stack,
      statusCode,
    });
  } else {
    // In production, only log unexpected errors
    if (!(err instanceof AppError)) {
      console.error('Unexpected error:', err);
    }
  }

  // Send error response
  const errorResponse: ErrorResponse = {
    success: false,
    error: {
      message,
      code,
      ...(config.NODE_ENV === 'development' && { stack: err.stack }),
    },
  };

  res.status(statusCode).json(errorResponse);
}

// 404 handler for undefined routes
export function notFoundHandler(_req: Request, _res: Response, next: NextFunction): void {
  next(createNotFoundError('Route'));
}
