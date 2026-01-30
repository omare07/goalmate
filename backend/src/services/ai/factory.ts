// AI Provider Factory
// Creates and manages AI provider instances

import { AnthropicProvider } from './providers/anthropic.js';
import { OpenRouterProvider } from './providers/openrouter.js';
import type { AIProvider, AIProviderType } from './types.js';
import { config } from '../../config/index.js';

let providerInstance: AIProvider | null = null;

export function createAIProvider(
  providerType?: AIProviderType,
  providerConfig?: { apiKey?: string; model?: string }
): AIProvider {
  const type = providerType ?? (config.AI_PROVIDER as AIProviderType);
  const apiKey = providerConfig?.apiKey;
  const model = providerConfig?.model;

  switch (type) {
    case 'anthropic': {
      const key = apiKey ?? config.ANTHROPIC_API_KEY;
      if (!key) {
        throw new Error('Anthropic API key is required');
      }
      return new AnthropicProvider(key, model);
    }

    case 'openrouter': {
      const key = apiKey ?? config.OPENROUTER_API_KEY;
      if (!key) {
        throw new Error('OpenRouter API key is required');
      }
      return new OpenRouterProvider(key, model ?? config.OPENROUTER_MODEL);
    }

    default:
      throw new Error(`Unsupported AI provider: ${type}`);
  }
}

/**
 * Get singleton AI provider instance
 */
export function getAIProvider(): AIProvider {
  if (!providerInstance) {
    providerInstance = createAIProvider();
  }
  return providerInstance;
}

/**
 * Reset provider instance (useful for testing or switching providers)
 */
export function resetAIProvider(): void {
  providerInstance = null;
}
