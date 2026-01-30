// Note AI Service
// AI-powered features for note categorization, tagging, and enhancement

import Anthropic from '@anthropic-ai/sdk';
import { logger } from '../utils/logger.js';

const anthropic = new Anthropic({
  apiKey: process.env.ANTHROPIC_API_KEY,
});

export interface NoteAIEnhancement {
  category?: string;
  tags: string[];
  summary?: string;
  entities?: {
    people: string[];
    places: string[];
    topics: string[];
    dates: string[];
  };
  actionItems?: string[];
  sentiment?: 'positive' | 'neutral' | 'negative';
}

/**
 * Analyze note content and generate AI enhancements
 */
export async function enhanceNote(title: string, content: string): Promise<NoteAIEnhancement> {
  logger.info('Enhancing note with AI', { title });

  const prompt = `Analyze this note and provide structured metadata:

Title: ${title}
Content: ${content}

Please provide:
1. Category (one of: meeting, idea, journal, list, reference, task, personal, work, other)
2. Relevant tags (3-5 keywords)
3. Brief summary (1-2 sentences) if content is long (>200 words)
4. Extracted entities:
   - People mentioned
   - Places mentioned
   - Topics/subjects
   - Dates mentioned
5. Action items (if any tasks or to-dos are mentioned)
6. Overall sentiment (positive, neutral, or negative)

Respond in JSON format:
{
  "category": "string",
  "tags": ["string"],
  "summary": "string or null",
  "entities": {
    "people": ["string"],
    "places": ["string"],
    "topics": ["string"],
    "dates": ["string"]
  },
  "actionItems": ["string"],
  "sentiment": "positive|neutral|negative"
}`;

  try {
    const message = await anthropic.messages.create({
      model: 'claude-sonnet-4-20250514',
      max_tokens: 1024,
      messages: [
        {
          role: 'user',
          content: prompt,
        },
      ],
    });

    const responseText = message.content[0].type === 'text' ? message.content[0].text : '';
    
    // Extract JSON from response (Claude might wrap it in markdown)
    const jsonMatch = responseText.match(/\{[\s\S]*\}/);
    if (!jsonMatch) {
      throw new Error('No JSON found in AI response');
    }

    const enhancement = JSON.parse(jsonMatch[0]) as NoteAIEnhancement;
    return enhancement;
  } catch (error) {
    logger.error('Error enhancing note with AI', { error });
    // Return basic fallback
    return {
      tags: [],
      category: 'other',
    };
  }
}

/**
 * Generate tags from note content
 */
export async function generateTags(content: string, maxTags = 5): Promise<string[]> {
  logger.info('Generating tags for note');

  const prompt = `Extract ${maxTags} relevant keywords/tags from this text. Return only the tags as a JSON array of strings.

Text: ${content.substring(0, 500)}

Respond with JSON array: ["tag1", "tag2", ...]`;

  try {
    const message = await anthropic.messages.create({
      model: 'claude-sonnet-4-20250514',
      max_tokens: 256,
      messages: [
        {
          role: 'user',
          content: prompt,
        },
      ],
    });

    const responseText = message.content[0].type === 'text' ? message.content[0].text : '';
    const jsonMatch = responseText.match(/\[[\s\S]*\]/);
    
    if (!jsonMatch) {
      return [];
    }

    const tags = JSON.parse(jsonMatch[0]) as string[];
    return tags.slice(0, maxTags);
  } catch (error) {
    logger.error('Error generating tags', { error });
    return [];
  }
}

/**
 * Categorize note content
 */
export async function categorizeNote(title: string, content: string): Promise<string> {
  const categories = ['meeting', 'idea', 'journal', 'list', 'reference', 'task', 'personal', 'work', 'other'];
  
  const prompt = `Categorize this note into one of these categories: ${categories.join(', ')}

Title: ${title}
Content: ${content.substring(0, 300)}

Respond with just the category name, nothing else.`;

  try {
    const message = await anthropic.messages.create({
      model: 'claude-haiku-4-20250514', // Use Haiku for simple categorization
      max_tokens: 32,
      messages: [
        {
          role: 'user',
          content: prompt,
        },
      ],
    });

    const category = message.content[0].type === 'text' ? message.content[0].text.trim().toLowerCase() : 'other';
    
    // Validate category
    if (categories.includes(category)) {
      return category;
    }
    
    return 'other';
  } catch (error) {
    logger.error('Error categorizing note', { error });
    return 'other';
  }
}

/**
 * Extract entities from note content
 */
export async function extractEntities(content: string) {
  const prompt = `Extract entities from this text:

${content}

Provide:
- People mentioned (names)
- Places mentioned (locations, cities, countries)
- Topics/subjects discussed
- Dates mentioned

Respond in JSON format:
{
  "people": ["string"],
  "places": ["string"],
  "topics": ["string"],
  "dates": ["string"]
}`;

  try {
    const message = await anthropic.messages.create({
      model: 'claude-sonnet-4-20250514',
      max_tokens: 512,
      messages: [
        {
          role: 'user',
          content: prompt,
        },
      ],
    });

    const responseText = message.content[0].type === 'text' ? message.content[0].text : '';
    const jsonMatch = responseText.match(/\{[\s\S]*\}/);
    
    if (!jsonMatch) {
      return { people: [], places: [], topics: [], dates: [] };
    }

    return JSON.parse(jsonMatch[0]);
  } catch (error) {
    logger.error('Error extracting entities', { error });
    return { people: [], places: [], topics: [], dates: [] };
  }
}

/**
 * Generate a summary for long notes
 */
export async function summarizeNote(content: string): Promise<string | null> {
  // Only summarize if content is long enough
  if (content.length < 500) {
    return null;
  }

  const prompt = `Summarize this note in 1-2 concise sentences:

${content}

Provide just the summary, nothing else.`;

  try {
    const message = await anthropic.messages.create({
      model: 'claude-haiku-4-20250514',
      max_tokens: 128,
      messages: [
        {
          role: 'user',
          content: prompt,
        },
      ],
    });

    const summary = message.content[0].type === 'text' ? message.content[0].text.trim() : null;
    return summary;
  } catch (error) {
    logger.error('Error summarizing note', { error });
    return null;
  }
}

/**
 * Detect action items in note content
 */
export async function detectActionItems(content: string): Promise<string[]> {
  const prompt = `Identify any action items, tasks, or to-dos mentioned in this text:

${content}

Return them as a JSON array of strings. If none found, return empty array.

Respond with JSON array: ["action1", "action2", ...]`;

  try {
    const message = await anthropic.messages.create({
      model: 'claude-sonnet-4-20250514',
      max_tokens: 512,
      messages: [
        {
          role: 'user',
          content: prompt,
        },
      ],
    });

    const responseText = message.content[0].type === 'text' ? message.content[0].text : '';
    const jsonMatch = responseText.match(/\[[\s\S]*\]/);
    
    if (!jsonMatch) {
      return [];
    }

    return JSON.parse(jsonMatch[0]) as string[];
  } catch (error) {
    logger.error('Error detecting action items', { error });
    return [];
  }
}

export const noteAIService = {
  enhanceNote,
  generateTags,
  categorizeNote,
  extractEntities,
  summarizeNote,
  detectActionItems,
};
