// OpenRouter AI Provider
// Supports multiple LLM models through OpenRouter API

import type {
  AIProvider,
  AIMessage,
  AIResponse,
  AIStreamChunk,
  AIConfig,
  AITool,
} from '../types.js';

interface OpenRouterMessage {
  role: string;
  content: string;
}

interface OpenRouterResponse {
  id: string;
  choices: Array<{
    message: {
      role: string;
      content: string;
      tool_calls?: Array<{
        id: string;
        type: 'function';
        function: {
          name: string;
          arguments: string;
        };
      }>;
    };
    finish_reason: string;
  }>;
  usage?: {
    total_tokens: number;
  };
  model: string;
}

export class OpenRouterProvider implements AIProvider {
  private apiKey: string;
  private baseUrl = 'https://openrouter.ai/api/v1';
  private defaultModel: string;

  constructor(apiKey: string, defaultModel: string = 'google/gemini-2.0-flash-exp:free') {
    if (!apiKey) {
      throw new Error('OpenRouter API key is required');
    }
    this.apiKey = apiKey;
    this.defaultModel = defaultModel;
  }

  getName(): string {
    return 'openrouter';
  }

  getDefaultModel(): string {
    return this.defaultModel;
  }

  async chat(messages: AIMessage[], config?: Partial<AIConfig>, tools?: AITool[]): Promise<AIResponse> {
    const requestBody: Record<string, unknown> = {
      model: config?.model ?? this.defaultModel,
      messages: this.convertMessages(messages),
      temperature: config?.temperature ?? 0.7,
      max_tokens: config?.maxTokens ?? 4096,
    };

    // Add tools if provided
    if (tools && tools.length > 0) {
      requestBody.tools = tools.map((tool) => ({
        type: 'function',
        function: {
          name: tool.name,
          description: tool.description,
          parameters: tool.parameters,
        },
      }));
    }

    const response = await fetch(`${this.baseUrl}/chat/completions`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${this.apiKey}`,
        'HTTP-Referer': 'https://goalmate.ai',
        'X-Title': 'GoalMate',
      },
      body: JSON.stringify(requestBody),
    });

    if (!response.ok) {
      const errorText = await response.text();
      throw new Error(`OpenRouter API error (${response.status}): ${errorText}`);
    }

    const data = (await response.json()) as OpenRouterResponse;
    const choice = data.choices[0];

    if (!choice) {
      throw new Error('No response from OpenRouter');
    }

    const aiResponse: AIResponse = {
      content: choice.message.content ?? '',
      model: data.model,
      tokensUsed: data.usage?.total_tokens ?? undefined,
      finishReason: choice.finish_reason ?? undefined,
    };

    // Parse tool calls if present
    if (choice.message.tool_calls && choice.message.tool_calls.length > 0) {
      aiResponse.toolCalls = choice.message.tool_calls.map((tc) => ({
        id: tc.id,
        name: tc.function.name,
        arguments: JSON.parse(tc.function.arguments) as Record<string, unknown>,
      }));
    }

    return aiResponse;
  }

  async *streamChat(
    messages: AIMessage[],
    config?: Partial<AIConfig>,
    tools?: AITool[]
  ): AsyncGenerator<AIStreamChunk> {
    const requestBody: Record<string, unknown> = {
      model: config?.model ?? this.defaultModel,
      messages: this.convertMessages(messages),
      temperature: config?.temperature ?? 0.7,
      max_tokens: config?.maxTokens ?? 4096,
      stream: true,
    };

    // Add tools if provided
    if (tools && tools.length > 0) {
      requestBody.tools = tools.map((tool) => ({
        type: 'function',
        function: {
          name: tool.name,
          description: tool.description,
          parameters: tool.parameters,
        },
      }));
    }

    const response = await fetch(`${this.baseUrl}/chat/completions`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${this.apiKey}`,
        'HTTP-Referer': 'https://goalmate.ai',
        'X-Title': 'GoalMate',
      },
      body: JSON.stringify(requestBody),
    });

    if (!response.ok) {
      const errorText = await response.text();
      throw new Error(`OpenRouter API error (${response.status}): ${errorText}`);
    }

    if (!response.body) {
      throw new Error('No response body from OpenRouter');
    }

    const reader = response.body.getReader();
    const decoder = new TextDecoder();
    let buffer = '';

    try {
      while (true) {
        const { done, value } = await reader.read();
        if (done) break;

        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split('\n');
        buffer = lines.pop() ?? '';

        for (const line of lines) {
          if (line.startsWith('data: ')) {
            const data = line.slice(6);
            if (data === '[DONE]') {
              yield { content: '', done: true };
              return;
            }

            try {
              const parsed = JSON.parse(data);
              const delta = parsed.choices?.[0]?.delta;

              if (delta?.content) {
                yield { content: delta.content, done: false };
              }

              // Handle tool calls in streaming (if supported by model)
              if (delta?.tool_calls) {
                for (const tc of delta.tool_calls) {
                  const parsedArgs = tc.function?.arguments
                    ? (JSON.parse(tc.function.arguments) as Record<string, unknown>)
                    : undefined;
                  yield {
                    toolCall: parsedArgs
                      ? {
                          id: tc.id,
                          name: tc.function?.name ?? '',
                          arguments: parsedArgs,
                        }
                      : null,
                    done: false,
                  };
                }
              }
            } catch (parseError) {
              // Skip malformed JSON chunks
              console.error('Error parsing streaming chunk:', parseError);
            }
          }
        }
      }
    } finally {
      reader.releaseLock();
    }

    yield { content: '', done: true };
  }

  private convertMessages(messages: AIMessage[]): OpenRouterMessage[] {
    return messages.map((msg) => ({
      role: msg.role,
      content: msg.content,
    }));
  }
}
