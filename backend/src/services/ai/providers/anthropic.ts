// Anthropic Claude AI Provider
// Direct integration with Anthropic API

import Anthropic from '@anthropic-ai/sdk';
import type {
  AIProvider,
  AIMessage,
  AIResponse,
  AIStreamChunk,
  AIConfig,
  AITool,
} from '../types.js';

export class AnthropicProvider implements AIProvider {
  private client: Anthropic;
  private defaultModel: string;

  constructor(apiKey: string, defaultModel: string = 'claude-sonnet-4-20250514') {
    if (!apiKey) {
      throw new Error('Anthropic API key is required');
    }
    this.client = new Anthropic({ apiKey });
    this.defaultModel = defaultModel;
  }

  getName(): string {
    return 'anthropic';
  }

  getDefaultModel(): string {
    return this.defaultModel;
  }

  async chat(messages: AIMessage[], config?: Partial<AIConfig>, tools?: AITool[]): Promise<AIResponse> {
    const systemMessage = messages.find((m) => m.role === 'system');
    const conversationMessages = messages.filter((m) => m.role !== 'system');

    const requestParams: Anthropic.MessageCreateParams = {
      model: config?.model ?? this.defaultModel,
      max_tokens: config?.maxTokens ?? 4096,
      temperature: config?.temperature ?? 0.7,
      messages: conversationMessages.map((msg) => ({
        role: msg.role === 'user' ? 'user' : 'assistant',
        content: msg.content,
      })),
    };

    if (systemMessage) {
      requestParams.system = systemMessage.content;
    }

    if (tools && tools.length > 0) {
      requestParams.tools = tools.map((tool) => ({
        name: tool.name,
        description: tool.description,
        input_schema: tool.parameters,
      }));
    }

    const response = await this.client.messages.create(requestParams);

    const textContent = response.content.find((c) => c.type === 'text');
    const toolUse = response.content.filter((c) => c.type === 'tool_use');

    const aiResponse: AIResponse = {
      content: textContent?.type === 'text' ? textContent.text : '',
      model: response.model,
      tokensUsed: response.usage.input_tokens + response.usage.output_tokens,
      finishReason: response.stop_reason ? response.stop_reason : undefined,
    };

    if (toolUse.length > 0) {
      aiResponse.toolCalls = toolUse.map((tc) => {
        if (tc.type !== 'tool_use') {
          throw new Error('Expected tool_use content block');
        }
        return {
          id: tc.id,
          name: tc.name,
          arguments: tc.input as Record<string, unknown>,
        };
      });
    }

    return aiResponse;
  }

  async *streamChat(
    messages: AIMessage[],
    config?: Partial<AIConfig>,
    tools?: AITool[]
  ): AsyncGenerator<AIStreamChunk> {
    const systemMessage = messages.find((m) => m.role === 'system');
    const conversationMessages = messages.filter((m) => m.role !== 'system');

    const requestParams: Anthropic.MessageStreamParams = {
      model: config?.model ?? this.defaultModel,
      max_tokens: config?.maxTokens ?? 4096,
      temperature: config?.temperature ?? 0.7,
      messages: conversationMessages.map((msg) => ({
        role: msg.role === 'user' ? 'user' : 'assistant',
        content: msg.content,
      })),
      stream: true,
    };

    if (systemMessage) {
      requestParams.system = systemMessage.content;
    }

    if (tools && tools.length > 0) {
      requestParams.tools = tools.map((tool) => ({
        name: tool.name,
        description: tool.description,
        input_schema: tool.parameters,
      }));
    }

    const stream = this.client.messages.stream(requestParams);

    for await (const event of stream) {
      if (event.type === 'content_block_delta') {
        if (event.delta.type === 'text_delta') {
          yield {
            content: event.delta.text,
            done: false,
          };
        } else if (event.delta.type === 'input_json_delta') {
          // Tool use in progress - accumulate JSON
          yield {
            content: '',
            done: false,
          };
        }
      } else if (event.type === 'message_stop') {
        yield {
          content: '',
          done: true,
        };
      }
    }
  }
}
