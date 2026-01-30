
import { getAIProvider } from './ai/factory.js';
import { AIMessage } from './ai/types.js';

export interface ParsedFoodInput {
  originalText: string;
  quantity: number;
  unit: string | null;
  foodName: string;
  brand?: string | null;
  confidence: number;
}

export class FoodParsingService {
   /**
   * Parse a natural language string into a structured food item using LLM
   */
  async parse(text: string): Promise<ParsedFoodInput[]> {
    if (!text || text.trim().length === 0) return [];

    try {
      const provider = getAIProvider();
      
      const systemPrompt = `
        You are a food parser. Extract food items from natural language text.
        Return ONLY a JSON array of objects with these fields:
        - "quantity": number (default 1 if not specified)
        - "unit": string or null (normalized to singular, e.g. "cup", "gram", "slice")
        - "foodName": string (concise name)
        - "brand": string or null (if explicitly mentioned)
        - "confidence": number (0-1)

        Examples:
        Input: "2 eggs and a cup of milk"
        Output: [{"quantity": 2, "unit": null, "foodName": "egg", "brand": null, "confidence": 0.95}, {"quantity": 1, "unit": "cup", "foodName": "milk", "brand": null, "confidence": 0.95}]
        
        Input: "bowl of cereal"
        Output: [{"quantity": 1, "unit": "bowl", "foodName": "cereal", "brand": null, "confidence": 0.8}]
      `;

      const messages: AIMessage[] = [
        { role: 'system', content: systemPrompt },
        { role: 'user', content: text }
      ];

      // We ask for JSON. Most providers support it or follow instructions well.
      // Ideally we would use tool calling or JSON mode if supported by the provider interface abstraction.
      // Here we rely on the prompt.
      
      const response = await provider.chat(messages, { temperature: 0 });
      let content = response.content;
      
      // Clean up markdown code blocks if present
      content = content.replace(/```json\n?|\n?```/g, '').trim();
      
      const parsedItems = JSON.parse(content);
      
      if (Array.isArray(parsedItems)) {
        return parsedItems.map((item: any) => ({
            originalText: text,
            quantity: Number(item.quantity) || 1,
            unit: item.unit || null,
            foodName: item.foodName,
            brand: item.brand || null,
            confidence: Number(item.confidence) || 0.5
        }));
      }

      return [];
    } catch (error) {
      console.error('LLM Food Parsing failed:', error);
      // Fallback or empty? User prefers no brittle regex.
      // We could return a basic "1 unit of [text]" if critical, but LLM failure usually means API issue.
      return [];
    }
  }
}

export const foodParsingService = new FoodParsingService();
