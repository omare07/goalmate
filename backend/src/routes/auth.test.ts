// Authentication Routes Tests
// Tests for auth endpoints

import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import request from 'supertest';
import app from '../app.js';
import { db } from '../config/index.js';
import { hashPassword } from '../utils/password.js';

describe('Authentication Routes', () => {
  describe('POST /api/v1/auth/register', () => {
    afterEach(async () => {
      // Clean up test user
      await db.user.deleteMany({
        where: {
          email: {
            contains: 'test',
          },
        },
      });
    });

    it('should register a new user with valid data', async () => {
      const response = await request(app).post('/api/v1/auth/register').send({
        email: 'test@example.com',
        password: 'Password123',
        name: 'Test User',
      });

      expect(response.status).toBe(201);
      expect(response.body.success).toBe(true);
      expect(response.body.data.user).toBeDefined();
      expect(response.body.data.user.email).toBe('test@example.com');
      expect(response.body.data.token).toBeDefined();
    });

    it('should reject registration with existing email', async () => {
      // Create a user first
      const passwordHash = await hashPassword('Password123');
      await db.user.create({
        data: {
          email: 'existing@example.com',
          passwordHash,
          name: 'Existing User',
          preferences: {
            create: {},
          },
        },
      });

      const response = await request(app).post('/api/v1/auth/register').send({
        email: 'existing@example.com',
        password: 'Password123',
        name: 'Test User',
      });

      expect(response.status).toBe(400);
      expect(response.body.success).toBe(false);
      expect(response.body.error.code).toBe('EMAIL_EXISTS');
    });

    it('should reject registration with invalid email', async () => {
      const response = await request(app).post('/api/v1/auth/register').send({
        email: 'invalid-email',
        password: 'Password123',
        name: 'Test User',
      });

      expect(response.status).toBe(400);
    });

    it('should reject registration with weak password', async () => {
      const response = await request(app).post('/api/v1/auth/register').send({
        email: 'test@example.com',
        password: 'weak',
        name: 'Test User',
      });

      expect(response.status).toBe(400);
    });
  });

  describe('POST /api/v1/auth/login', () => {
    let testUser: any;

    beforeEach(async () => {
      const passwordHash = await hashPassword('Password123');
      testUser = await db.user.create({
        data: {
          email: 'logintest@example.com',
          passwordHash,
          name: 'Login Test',
          preferences: {
            create: {},
          },
        },
      });
    });

    afterEach(async () => {
      await db.user.delete({
        where: { id: testUser.id },
      });
    });

    it('should login with valid credentials', async () => {
      const response = await request(app).post('/api/v1/auth/login').send({
        email: 'logintest@example.com',
        password: 'Password123',
      });

      expect(response.status).toBe(200);
      expect(response.body.success).toBe(true);
      expect(response.body.data.user).toBeDefined();
      expect(response.body.data.token).toBeDefined();
    });

    it('should reject login with wrong password', async () => {
      const response = await request(app).post('/api/v1/auth/login').send({
        email: 'logintest@example.com',
        password: 'WrongPassword123',
      });

      expect(response.status).toBe(401);
      expect(response.body.success).toBe(false);
      expect(response.body.error.code).toBe('INVALID_CREDENTIALS');
    });

    it('should reject login with non-existent email', async () => {
      const response = await request(app).post('/api/v1/auth/login').send({
        email: 'nonexistent@example.com',
        password: 'Password123',
      });

      expect(response.status).toBe(401);
      expect(response.body.error.code).toBe('INVALID_CREDENTIALS');
    });
  });

  describe('GET /api/v1/auth/me', () => {
    let testUser: any;
    let authToken: string;

    beforeEach(async () => {
      // Register a user to get token
      const registerResponse = await request(app)
        .post('/api/v1/auth/register')
        .send({
          email: 'metest@example.com',
          password: 'Password123',
          name: 'Me Test',
        });

      authToken = registerResponse.body.data.token;
      testUser = registerResponse.body.data.user;
    });

    afterEach(async () => {
      await db.user.delete({
        where: { id: testUser.id },
      });
    });

    it('should get current user with valid token', async () => {
      const response = await request(app)
        .get('/api/v1/auth/me')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(response.body.success).toBe(true);
      expect(response.body.data.user.email).toBe('metest@example.com');
    });

    it('should reject request without token', async () => {
      const response = await request(app).get('/api/v1/auth/me');

      expect(response.status).toBe(401);
    });

    it('should reject request with invalid token', async () => {
      const response = await request(app)
        .get('/api/v1/auth/me')
        .set('Authorization', 'Bearer invalid-token');

      expect(response.status).toBe(401);
    });
  });
});
