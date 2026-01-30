// AI Service Type Definitions
// Provides abstraction layer for different AI providers

export type MessageRole = 'user' | 'assistant' | 'system';

export interface AIMessage {
  role: MessageRole;
  content: string;
}

export interface AITool {
  name: string;
  description: string;
  parameters: {
    type: 'object';
    properties: Record<string, unknown>;
    required?: string[];
  };
}

export interface AIToolCall {
  id: string;
  name: string;
  arguments: Record<string, unknown>;
}

export interface AIResponse {
  content: string;
  toolCalls?: AIToolCall[] | undefined;
  tokensUsed?: number | undefined;
  model?: string | undefined;
  finishReason?: string | undefined;
}

export interface AIStreamChunk {
  content?: string;
  toolCall?: Partial<AIToolCall> | null;
  done: boolean;
}

export interface AIConfig {
  model: string;
  temperature?: number;
  maxTokens?: number;
  topP?: number;
  frequencyPenalty?: number;
  presencePenalty?: number;
}

export interface AIProvider {
  /**
   * Send a chat completion request
   */
  chat(messages: AIMessage[], config?: Partial<AIConfig>, tools?: AITool[]): Promise<AIResponse>;

  /**
   * Stream a chat completion response
   */
  streamChat(
    messages: AIMessage[],
    config?: Partial<AIConfig>,
    tools?: AITool[]
  ): AsyncGenerator<AIStreamChunk>;

  /**
   * Get provider name
   */
  getName(): string;

  /**
   * Get default model
   */
  getDefaultModel(): string;
}

export type AIProviderType = 'anthropic' | 'openrouter';
