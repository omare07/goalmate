// Middleware exports
// Central export point for all middleware modules

export {
  errorHandler,
  notFoundHandler,
  AppError,
  createNotFoundError,
  createValidationError,
  createUnauthorizedError,
  createForbiddenError,
} from './errorHandler.js';

export {
  validate,
  validateBody,
  validateQuery,
  validateParams,
  isNonEmptyString,
  isPositiveInteger,
  isValidEmail,
  isValidUUID,
} from './validation.js';

export { authenticate, optionalAuthenticate, AuthError } from './auth.js';


