import type { Request, Response, NextFunction } from 'express';
import { conversationService } from '../services/conversation.service.js';
import { getAIProvider } from '../services/ai/factory.js';
import { AI_TOOLS, buildPrompt } from '../services/ai/prompts.js';
import { executeTools } from '../services/ai/tools.js';
import type { AIMessage } from '../services/ai/types.js';
import { logger } from '../utils/logger.js';

/**
 * Create a new conversation
 */
export async function createConversation(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const { title } = req.body;

    const conversation = await conversationService.createConversation({
      userId,
      title: title || null,
    });

    res.status(201).json({
      success: true,
      data: conversation,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get all conversations for the authenticated user
 */
export async function listConversations(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const conversations = await conversationService.getUserConversations(userId);

    res.json({
      success: true,
      data: conversations,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get a single conversation
 */
export async function getConversation(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const id = typeof req.params.id === 'string' ? req.params.id : '';
    if (!id) {
      res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
      return;
    }
    const conversation = await conversationService.getConversation(id, userId);

    if (!conversation) {
      res.status(404).json({
        success: false,
        error: { message: 'Conversation not found', code: 'NOT_FOUND' },
      });
      return;
    }

    res.json({
      success: true,
      data: conversation,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Delete a conversation
 */
export async function deleteConversation(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const id = typeof req.params.id === 'string' ? req.params.id : '';
    if (!id) {
      res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
      return;
    }
 await conversationService.deleteConversation(id, userId);

    res.json({
      success: true,
      data: { message: 'Conversation deleted successfully' },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Get messages for a conversation
 */
export async function getMessages(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const id = typeof req.params.id === 'string' ? req.params.id : '';
    if (!id) {
      res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
      return;
    }
    const limit = req.query.limit;
    const before = typeof req.query.before === 'string' ? req.query.before : undefined;

    // Verify user has access to this conversation
    const conversation = await conversationService.getConversation(id, userId);
    if (!conversation) {
      res.status(404).json({
        success: false,
        error: { message: 'Conversation not found', code: 'NOT_FOUND' },
      });
      return;
    }

    const messages = await conversationService.getMessages(
      id,
      limit ? parseInt(limit as string) : undefined,
      before as string | undefined
    );

    res.json({
      success: true,
      data: messages,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * Send a message and get AI response
 */
export async function sendMessage(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ success: false, error: { message: 'Unauthorized', code: 'UNAUTHORIZED' } });
      return;
    }

    const id = typeof req.params.id === 'string' ? req.params.id : '';
    if (!id) {
      res.status(400).json({ success: false, error: { message: 'Invalid ID', code: 'INVALID_INPUT' } });
      return;
    }
    const { content } = req.body;

    if (!content || typeof content !== 'string') {
      res.status(400).json({
        success: false,
        error: { message: 'Message content is required', code: 'INVALID_INPUT' },
      });
      return;
    }

    // Verify user has access to this conversation
    const conversation = await conversationService.getConversation(id, userId);
    if (!conversation) {
      res.status(404).json({
        success: false,
        error: { message: 'Conversation not found', code: 'NOT_FOUND' },
      });
      return;
    }

    // Save user message
    const userMessage = await conversationService.createMessage({
      conversationId: id,
      role: 'user',
      content,
    });

    // Get conversation context
    const context = await conversationService.getConversationContext(id, 10);

    // Build AI messages from context
    const aiMessages: AIMessage[] = [
      {
        role: 'system',
        content: buildPrompt(),
      },
      ...context.map((msg) => ({
        role: msg.role as 'user' | 'assistant',
        content: msg.content,
      })),
    ];

    // Get AI response
    const aiProvider = getAIProvider();
    const aiResponse = await aiProvider.chat(aiMessages, {}, AI_TOOLS);

    // Execute tools if AI requested them
    let toolResults = null;
    if (aiResponse.toolCalls && aiResponse.toolCalls.length > 0) {
      toolResults = await executeTools(aiResponse.toolCalls, userId);
      logger.info('Tool execution results', { toolResults });
    }

    // Save assistant message
    const assistantMessage = await conversationService.createMessage({
      conversationId: id,
      role: 'assistant',
      content: aiResponse.content,
      tokensUsed: aiResponse.tokensUsed ?? null,
      actionsTaken: aiResponse.toolCalls?.map((tc) => tc.name) ?? [],
      entities: aiResponse.toolCalls && aiResponse.toolCalls.length > 0 
        ? { toolCalls: aiResponse.toolCalls } 
        : null,
    });

    // Update conversation title if it's the first exchange
    if (context.length === 1 && !conversation.title) {
      // Generate title from first user message
      const title = content.slice(0, 50) + (content.length > 50 ? '...' : '');
      await conversationService.updateConversationTitle(id, title);
    }

    res.json({
      success: true,
      data: {
        userMessage,
        assistantMessage,
        toolResults,
      },
    });
  } catch (error) {
    logger.error('Error in sendMessage', { error });
    next(error);
  }
}
