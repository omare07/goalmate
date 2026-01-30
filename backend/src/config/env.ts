// Environment Configuration
// Handles environment variable validation and type-safe access

import dotenv from 'dotenv';

// Load environment variables from .env file
dotenv.config();

interface EnvironmentConfig {
  // Server
  NODE_ENV: 'development' | 'staging' | 'production' | 'test';
  PORT: number;
  HOST: string;

  // Database
  DATABASE_URL: string;

  // Redis
  REDIS_URL: string;

  // Authentication
  JWT_SECRET: string;
  JWT_EXPIRY: string;

  // AI Services
  AI_PROVIDER: 'openrouter' | 'anthropic';
  ANTHROPIC_API_KEY: string;
  OPENROUTER_API_KEY: string;
  OPENROUTER_MODEL: string;
  AI_MAX_TOKENS: number;
  AI_TEMPERATURE: number;

  // External APIs
  OPENFOODFACTS_API_URL: string;

  // CORS
  CORS_ORIGIN: string;

  // Rate Limiting
  RATE_LIMIT_WINDOW_MS: number;
  RATE_LIMIT_MAX_REQUESTS: number;
}

function getEnvVar(key: string, defaultValue?: string): string {
  const value = process.env[key] ?? defaultValue;
  if (value === undefined) {
    throw new Error(`Environment variable ${key} is required but not set`);
  }
  return value;
}

function getEnvVarAsNumber(key: string, defaultValue?: number): number {
  const stringValue = process.env[key];
  if (stringValue === undefined) {
    if (defaultValue !== undefined) {
      return defaultValue;
    }
    throw new Error(`Environment variable ${key} is required but not set`);
  }
  const value = parseInt(stringValue, 10);
  if (isNaN(value)) {
    throw new Error(`Environment variable ${key} must be a valid number`);
  }
  return value;
}

function validateNodeEnv(value: string): 'development' | 'staging' | 'production' | 'test' {
  if (value === 'development' || value === 'staging' || value === 'production' || value === 'test') {
    return value;
  }
  throw new Error(`Invalid NODE_ENV: ${value}. Must be 'development', 'staging', 'production', or 'test'`);
}

export const config: EnvironmentConfig = {
  // Server
  NODE_ENV: validateNodeEnv(getEnvVar('NODE_ENV', 'development')),
  PORT: getEnvVarAsNumber('PORT', 3000),
  HOST: getEnvVar('HOST', '0.0.0.0'),

  // Database
  DATABASE_URL: getEnvVar('DATABASE_URL', 'postgresql://localhost:5432/goalmate'),

  // Redis
  REDIS_URL: getEnvVar('REDIS_URL', 'redis://localhost:6379'),

  // Authentication
  JWT_SECRET: getEnvVar('JWT_SECRET', 'development-secret-change-in-production'),
  JWT_EXPIRY: getEnvVar('JWT_EXPIRY', '7d'),

  // AI Services
  AI_PROVIDER: (getEnvVar('AI_PROVIDER', 'openrouter') as 'openrouter' | 'anthropic'),
  ANTHROPIC_API_KEY: getEnvVar('ANTHROPIC_API_KEY', ''),
  OPENROUTER_API_KEY: getEnvVar('OPENROUTER_API_KEY', ''),
  OPENROUTER_MODEL: getEnvVar('OPENROUTER_MODEL', 'google/gemini-2.0-flash-exp:free'),
  AI_MAX_TOKENS: getEnvVarAsNumber('AI_MAX_TOKENS', 4096),
  AI_TEMPERATURE: parseFloat(getEnvVar('AI_TEMPERATURE', '0.7')),

  // External APIs
  OPENFOODFACTS_API_URL: getEnvVar('OPENFOODFACTS_API_URL', 'https://world.openfoodfacts.org'),

  // CORS
  CORS_ORIGIN: getEnvVar('CORS_ORIGIN', 'http://localhost:3000'),

  // Rate Limiting
  RATE_LIMIT_WINDOW_MS: getEnvVarAsNumber('RATE_LIMIT_WINDOW_MS', 60000),
  RATE_LIMIT_MAX_REQUESTS: getEnvVarAsNumber('RATE_LIMIT_MAX_REQUESTS', 100),
};

export default config;
