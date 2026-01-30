// Conversation Service
// Business logic for managing conversations and messages

import { prisma } from '../config/database.js';
import type { Conversation, Message } from '../../prisma/generated/prisma/index.js';

export interface CreateConversationData {
  userId: string;
  title?: string | null;
}

export interface CreateMessageData {
  conversationId: string;
  role: 'user' | 'assistant';
  content: string;
  intent?: string | null;
  entities?: Record<string, unknown> | null;
  actionsTaken?: string[];
  tokensUsed?: number | null;
}

export class ConversationService {
  /**
   * Create a new conversation
   */
  async createConversation(data: CreateConversationData): Promise<Conversation> {
    return await prisma.conversation.create({
      data: {
        userId: data.userId,
        title: data.title ?? null,
        isActive: true,
      },
    });
  }

  /**
   * Get all conversations for a user
   */
  async getUserConversations(userId: string): Promise<Conversation[]> {
    return await prisma.conversation.findMany({
      where: {
        userId,
        isActive: true,
      },
      orderBy: {
        updatedAt: 'desc',
      },
      include: {
        messages: {
          take: 1,
          orderBy: {
            createdAt: 'desc',
          },
        },
      },
    });
  }

  /**
   * Get a single conversation by ID
   */
  async getConversation(id: string, userId: string): Promise<Conversation | null> {
    return await prisma.conversation.findFirst({
      where: {
        id,
        userId,
      },
    });
  }

  /**
   * Delete a conversation
   */
  async deleteConversation(id: string, userId: string): Promise<void> {
    await prisma.conversation.update({
      where: {
        id,
        userId,
      },
      data: {
        isActive: false,
      },
    });
  }

  /**
   * Create a message in a conversation
   */
  async createMessage(data: CreateMessageData): Promise<Message> {
    // Update conversation's updatedAt timestamp
    await prisma.conversation.update({
      where: {
        id: data.conversationId,
      },
      data: {
        updatedAt: new Date(),
      },
    });

    return await prisma.message.create({
      data: {
        conversationId: data.conversationId,
        role: data.role,
        content: data.content,
        intent: data.intent ?? null,
        entities: data.entities ? JSON.parse(JSON.stringify(data.entities)) : null,
        actionsTaken: data.actionsTaken ?? [],
        tokensUsed: data.tokensUsed ?? null,
      },
    });
  }

  /**
   * Get messages for a conversation
   */
  async getMessages(conversationId: string, limit = 50, before?: string): Promise<Message[]> {
    return await prisma.message.findMany({
      where: {
        conversationId,
        ...(before
          ? {
              createdAt: {
                lt: new Date(before),
              },
            }
          : {}),
      },
      orderBy: {
        createdAt: 'desc',
      },
      take: limit,
    });
  }

  /**
   * Get conversation context (recent messages for AI)
   */
  async getConversationContext(conversationId: string, limit = 10): Promise<Message[]> {
    const messages = await prisma.message.findMany({
      where: {
        conversationId,
      },
      orderBy: {
        createdAt: 'desc',
      },
      take: limit,
    });

    // Return in chronological order
    return messages.reverse();
  }

  /**
   * Update conversation title (auto-generated from first message)
   */
  async updateConversationTitle(id: string, title: string): Promise<void> {
    await prisma.conversation.update({
      where: {
        id,
      },
      data: {
        title,
      },
    });
  }
}

export const conversationService = new ConversationService();
