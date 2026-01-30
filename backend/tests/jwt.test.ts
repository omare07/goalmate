// JWT Utility Tests
// Tests for JWT token generation and verification

import { describe, it, expect } from 'vitest';
import { generateToken, verifyToken, generateSecureToken } from '../src/utils/jwt.js';

describe('JWT Utilities', () => {
  describe('generateToken', () => {
    it('should generate a valid JWT token', () => {
      const payload = {
        userId: 'user123',
        email: 'test@example.com',
      };

      const token = generateToken(payload);

      expect(token).toBeDefined();
      expect(typeof token).toBe('string');
      expect(token.split('.')).toHaveLength(3);
    });
  });

  describe('verifyToken', () => {
    it('should verify a valid token', () => {
      const payload = {
        userId: 'user123',
        email: 'test@example.com',
      };

      const token = generateToken(payload);
      const verified = verifyToken(token);

      expect(verified).not.toBeNull();
      expect(verified?.userId).toBe('user123');
      expect(verified?.email).toBe('test@example.com');
    });

    it('should reject invalid token format', () => {
      const verified = verifyToken('invalid-token');
      expect(verified).toBeNull();
    });

    it('should reject token with invalid signature', () => {
      const payload = {
        userId: 'user123',
        email: 'test@example.com',
      };

      const token = generateToken(payload);
      const parts = token.split('.');
      const tamperedToken = `${parts[0]}.${parts[1]}.invalid-signature`;

      const verified = verifyToken(tamperedToken);
      expect(verified).toBeNull();
    });
  });

  describe('generateSecureToken', () => {
    it('should generate a random token', () => {
      const token = generateSecureToken();

      expect(token).toBeDefined();
      expect(typeof token).toBe('string');
      expect(token.length).toBeGreaterThan(0);
    });

    it('should generate different tokens on each call', () => {
      const token1 = generateSecureToken();
      const token2 = generateSecureToken();

      expect(token1).not.toBe(token2);
    });

    it('should generate token with custom length', () => {
      const length = 16;
      const token = generateSecureToken(length);

      expect(token.length).toBe(length * 2); // hex encoding doubles the length
    });
  });
});
