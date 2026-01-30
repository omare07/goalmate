// Conversation Routes
// API routes for conversation management

import { Router } from 'express';
import { authenticate } from '../middleware/auth.js';
import {
  createConversation,
  listConversations,
  getConversation,
  deleteConversation,
  getMessages,
  sendMessage,
} from '../controllers/conversations.controller.js';

const router = Router();

// All conversation routes require authentication
router.use(authenticate);

// Conversation management
router.post('/', createConversation);
router.get('/', listConversations);
router.get('/:id', getConversation);
router.delete('/:id', deleteConversation);

// Message management
router.get('/:id/messages', getMessages);
router.post('/:id/messages', sendMessage);

export default router;
