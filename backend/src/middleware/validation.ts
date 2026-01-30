// Request validation middleware
// Provides request validation using type guards and Zod schemas

import type { Request, Response, NextFunction } from 'express';
import { ZodSchema, ZodError } from 'zod';
import { createValidationError } from './errorHandler.js';

// Generic validation function type
type ValidatorFn<T> = (data: unknown) => data is T;

// Validate request body with type guard
export function validateBody<T>(validator: ValidatorFn<T>) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!validator(req.body)) {
      next(createValidationError('Invalid request body'));
      return;
    }
    next();
  };
}

// Validate request body with Zod schema
export function validate<T>(schema: ZodSchema<T>) {
  return (req: Request, res: Response, next: NextFunction): void => {
    try {
      const result = schema.safeParse(req.body);
      if (!result.success) {
        const zodError = result.error as ZodError;
        const errorDetails = zodError.issues.map((issue) => ({
          field: issue.path.join('.'),
          message: issue.message,
        }));
        res.status(400).json({
          success: false,
          error: {
            message: 'Validation failed',
            code: 'VALIDATION_ERROR',
            details: { errors: errorDetails },
          },
        });
        return;
      }
      req.body = result.data;
      next();
    } catch (error) {
      next(createValidationError('Validation failed'));
    }
  };
}

// Validate request query params
export function validateQuery<T>(validator: ValidatorFn<T>) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!validator(req.query)) {
      next(createValidationError('Invalid query parameters'));
      return;
    }
    next();
  };
}

// Validate request params
export function validateParams<T>(validator: ValidatorFn<T>) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!validator(req.params)) {
      next(createValidationError('Invalid route parameters'));
      return;
    }
    next();
  };
}

// Common validators
export function isNonEmptyString(value: unknown): value is string {
  return typeof value === 'string' && value.trim().length > 0;
}

export function isPositiveInteger(value: unknown): value is number {
  return typeof value === 'number' && Number.isInteger(value) && value > 0;
}

export function isValidEmail(value: unknown): value is string {
  if (typeof value !== 'string') return false;
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(value);
}

export function isValidUUID(value: unknown): value is string {
  if (typeof value !== 'string') return false;
  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
  return uuidRegex.test(value);
}

