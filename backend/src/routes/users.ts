// User Routes
// Handles user profile and preferences management

import { Router, Request, Response } from 'express';
import { z } from 'zod';
import { validate, authenticate } from '../middleware/index.js';
import { db } from '../config/index.js';
import { hashPassword } from '../utils/password.js';

const router = Router();

// All user routes require authentication
router.use(authenticate);

// Validation schemas
const updateProfileSchema = z.object({
  name: z.string().min(2, 'Name must be at least 2 characters').optional(),
  avatarUrl: z.string().url('Invalid avatar URL').optional(),
});

const updatePreferencesSchema = z.object({
  aiConversationStyle: z.enum(['formal', 'casual', 'concise', 'detailed', 'balanced']).optional(),
  aiConfirmationMode: z.enum(['always', 'never', 'smart']).optional(),
  taskAlerts: z.boolean().optional(),
  mealReminders: z.boolean().optional(),
  dailySummary: z.boolean().optional(),
  quietHoursStart: z.string().regex(/^\d{2}:\d{2}$/, 'Must be in HH:mm format').optional(),
  quietHoursEnd: z.string().regex(/^\d{2}:\d{2}$/, 'Must be in HH:mm format').optional(),
  voiceInputEnabled: z.boolean().optional(),
  voiceOutputEnabled: z.boolean().optional(),
  theme: z.enum(['light', 'dark', 'system']).optional(),
  dateFormat: z.string().optional(),
  timeFormat: z.string().optional(),
});

const changePasswordSchema = z.object({
  currentPassword: z.string().min(1, 'Current password is required'),
  newPassword: z
    .string()
    .min(8, 'Password must be at least 8 characters')
    .regex(/[A-Z]/, 'Password must contain at least one uppercase letter')
    .regex(/[a-z]/, 'Password must contain at least one lowercase letter')
    .regex(/[0-9]/, 'Password must contain at least one number'),
});

/**
 * GET /api/v1/users/me
 * Get current user profile
 */
router.get('/me', async (req: Request, res: Response) => {
  try {
    const user = await db.user.findUnique({
      where: { id: req.user!.id },
      select: {
        id: true,
        email: true,
        name: true,
        avatarUrl: true,
        isVerified: true,
        createdAt: true,
        updatedAt: true,
      },
    });

    if (!user) {
      res.status(404).json({
        success: false,
        error: {
          message: 'User not found',
          code: 'USER_NOT_FOUND',
        },
      });
      return;
    }

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    console.error('Get user error:', error);
    res.status(500).json({
      success: false,
      error: {
        message: 'Failed to get user',
        code: 'GET_USER_FAILED',
      },
    });
  }
});

/**
 * PATCH /api/v1/users/me
 * Update user profile
 */
router.patch('/me', validate(updateProfileSchema), async (req: Request, res: Response) => {
  try {
    const { name, avatarUrl } = req.body as z.infer<typeof updateProfileSchema>;

    const user = await db.user.update({
      where: { id: req.user!.id },
      data: {
        ...(name && { name }),
        ...(avatarUrl && { avatarUrl }),
      },
      select: {
        id: true,
        email: true,
        name: true,
        avatarUrl: true,
        isVerified: true,
        updatedAt: true,
      },
    });

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    console.error('Update user error:', error);
    res.status(500).json({
      success: false,
      error: {
        message: 'Failed to update user',
        code: 'UPDATE_USER_FAILED',
      },
    });
  }
});

/**
 * DELETE /api/v1/users/me
 * Delete user account
 */
router.delete('/me', async (req: Request, res: Response) => {
  try {
    // Soft delete by deactivating account
    await db.user.update({
      where: { id: req.user!.id },
      data: { isActive: false },
    });

    res.json({
      success: true,
      data: {
        message: 'Account deactivated successfully',
      },
    });
  } catch (error) {
    console.error('Delete user error:', error);
    res.status(500).json({
      success: false,
      error: {
        message: 'Failed to delete user',
        code: 'DELETE_USER_FAILED',
      },
    });
  }
});

/**
 * GET /api/v1/users/preferences
 * Get user preferences
 */
router.get('/preferences', async (req: Request, res: Response) => {
  try {
    const preferences = await db.userPreferences.findUnique({
      where: { userId: req.user!.id },
    });

    if (!preferences) {
      res.status(404).json({
        success: false,
        error: {
          message: 'Preferences not found',
          code: 'PREFERENCES_NOT_FOUND',
        },
      });
      return;
    }

    res.json({
      success: true,
      data: { preferences },
    });
  } catch (error) {
    console.error('Get preferences error:', error);
    res.status(500).json({
      success: false,
      error: {
        message: 'Failed to get preferences',
        code: 'GET_PREFERENCES_FAILED',
      },
    });
  }
});

/**
 * PATCH /api/v1/users/preferences
 * Update user preferences
 */
router.patch(
  '/preferences',
  validate(updatePreferencesSchema),
  async (req: Request, res: Response) => {
    try {
      const updateData = req.body as z.infer<typeof updatePreferencesSchema>;
      
      // Filter out undefined values to satisfy Prisma's exactOptionalPropertyTypes
      const filteredData: Record<string, unknown> = {};
      for (const [key, value] of Object.entries(updateData)) {
        if (value !== undefined) {
          filteredData[key] = value;
        }
      }

      const preferences = await db.userPreferences.update({
        where: { userId: req.user!.id },
        data: filteredData,
      });

      res.json({
        success: true,
        data: { preferences },
      });
    } catch (error) {
      console.error('Update preferences error:', error);
      res.status(500).json({
        success: false,
        error: {
          message: 'Failed to update preferences',
          code: 'UPDATE_PREFERENCES_FAILED',
        },
      });
    }
  }
);

/**
 * POST /api/v1/users/change-password
 * Change user password
 */
router.post(
  '/change-password',
  validate(changePasswordSchema),
  async (req: Request, res: Response) => {
    try {
      const { currentPassword, newPassword } = req.body as z.infer<typeof changePasswordSchema>;

      // Get current user with password hash
      const user = await db.user.findUnique({
        where: { id: req.user!.id },
        select: { passwordHash: true },
      });

      if (!user) {
        res.status(404).json({
          success: false,
          error: {
            message: 'User not found',
            code: 'USER_NOT_FOUND',
          },
        });
        return;
      }

      // Verify current password
      const { verifyPassword } = await import('../utils/password.js');
      const isValid = await verifyPassword(currentPassword, user.passwordHash);

      if (!isValid) {
        res.status(401).json({
          success: false,
          error: {
            message: 'Current password is incorrect',
            code: 'INVALID_PASSWORD',
          },
        });
        return;
      }

      // Hash new password
      const newPasswordHash = await hashPassword(newPassword);

      // Update password
      await db.user.update({
        where: { id: req.user!.id },
        data: { passwordHash: newPasswordHash },
      });

      res.json({
        success: true,
        data: {
          message: 'Password changed successfully',
        },
      });
    } catch (error) {
      console.error('Change password error:', error);
      res.status(500).json({
        success: false,
        error: {
          message: 'Failed to change password',
          code: 'CHANGE_PASSWORD_FAILED',
        },
      });
    }
  }
);

export default router;
