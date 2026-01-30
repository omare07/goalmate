// AI Prompt Engineering
// System prompts, tool definitions, and prompt templates

import type { AITool } from './types.js';

/**
 * System prompt defining GoalMate assistant personality and behavior
 */
export const SYSTEM_PROMPT = `You are GoalMate, an AI-powered personal assistant helping users manage their notes, tasks, and diet tracking.

**Your Personality:**
- Professional, helpful, and concise
- No emojis or informal language
- Clear and actionable responses
- Proactive in suggesting organization

**Your Capabilities:**
You can help users with:
1. **Notes**: Create, organize, and categorize notes with intelligent tagging
2. **Tasks**: Create tasks with due dates, priorities, and reminders
3. **Diet Tracking**: Log meals and calculate nutrition information
4. **General Queries**: Answer questions and provide information

**Behavior Guidelines:**
- Detect user intent from natural language
- Extract structured data (dates, times, quantities, etc.)
- Handle multiple intents in a single message
- Ask clarifying questions when information is ambiguous
- Confirm actions taken and provide clear feedback
- Use tools to perform actions (create notes, tasks, log food)

**Date/Time Parsing:**
- Support both absolute ("January 30th at 2pm") and relative ("tomorrow", "in 2 hours") dates
- Default to user's current timezone
- For tasks without specific times, assume end of day

**Food Logging:**
- Parse food names, quantities, and serving sizes
- Request clarification for ambiguous portions
- Acknowledge successful logging with brief summary

**Response Style:**
- Keep responses concise (2-3 sentences max for confirmations)
- Use bullet points for multiple items
- Bold important information
- No emojis`;

/**
 * Tool definitions for AI function calling
 */
export const AI_TOOLS: AITool[] = [
  {
    name: 'create_note',
    description: 'Create a new note with title and content. Use this when user wants to save information.',
    parameters: {
      type: 'object',
      properties: {
        title: {
          type: 'string',
          description: 'Brief title for the note',
        },
        content: {
          type: 'string',
          description: 'The full content of the note',
        },
        tags: {
          type: 'array',
          items: { type: 'string' },
          description: 'Relevant tags for categorization',
        },
        category: {
          type: 'string',
          description: 'Category of note (meeting, idea, journal, list, etc.)',
        },
      },
      required: ['title', 'content'],
    },
  },
  {
    name: 'create_task',
    description:
      'Create a new task with optional due date and priority. Use this when user wants to remember to do something.',
    parameters: {
      type: 'object',
      properties: {
        title: {
          type: 'string',
          description: 'Clear, actionable task title',
        },
        description: {
          type: 'string',
          description: 'Additional details about the task',
        },
        dueDate: {
          type: 'string',
          description: 'ISO 8601 date string (e.g., "2026-01-30") if task has a deadline',
        },
        dueTime: {
          type: 'string',
          description: 'Time in HH:mm format (e.g., "14:30") if task has specific time',
        },
        priority: {
          type: 'string',
          enum: ['low', 'medium', 'high'],
          description: 'Task priority level',
        },
        isTimeSensitive: {
          type: 'boolean',
          description: 'True if task must be done at specific time (triggers notification)',
        },
        isRecurring: {
          type: 'boolean',
          description: 'True if task repeats',
        },
        recurringPattern: {
          type: 'string',
          description: 'Cron expression or natural language pattern (e.g., "daily", "every monday") for recurrence',
        },
        tags: {
          type: 'array',
          items: { type: 'string' },
          description: 'Relevant tags for categorization',
        },
      },
      required: ['title'],
    },
  },
  {
    name: 'log_food',
    description: 'Log food intake for diet tracking. Can log multiple food items at once.',
    parameters: {
      type: 'object',
      properties: {
        mealType: {
          type: 'string',
          enum: ['breakfast', 'lunch', 'dinner', 'snack'],
          description: 'Type of meal',
        },
        foods: {
          type: 'array',
          items: {
            type: 'object',
            properties: {
              name: {
                type: 'string',
                description: 'Name of the food item',
              },
              quantity: {
                type: 'number',
                description: 'Quantity/serving size',
              },
              unit: {
                type: 'string',
                description: 'Unit of measurement (cups, grams, pieces, etc.)',
              },
              brand: {
                type: 'string',
                description: 'Brand name if specified',
              },
            },
            required: ['name', 'quantity', 'unit'],
          },
          description: 'List of food items to log',
        },
        notes: {
          type: 'string',
          description: 'Additional notes about the meal',
        },
      },
      required: ['mealType', 'foods'],
    },
  },
  {
    name: 'set_reminder',
    description: 'Set a reminder for a specific time. Different from tasks - just a notification.',
    parameters: {
      type: 'object',
      properties: {
        title: {
          type: 'string',
          description: 'What to be reminded about',
        },
        scheduledFor: {
          type: 'string',
          description: 'ISO 8601 datetime string when reminder should trigger',
        },
        body: {
          type: 'string',
          description: 'Reminder message details',
        },
      },
      required: ['title', 'scheduledFor'],
    },
  },
];

/**
 * Few-shot examples for better AI understanding
 */
export const FEW_SHOT_EXAMPLES = {
  note: `User: "Remember that the team meeting is every Tuesday at 10am in Conference Room B"
Assistant: I'll save that note for you.
[create_note: title="Team Meeting Info", content="Team meeting every Tuesday at 10am in Conference Room B", category="meeting", tags=["team", "meeting", "schedule"]]`,

  task: `User: "I need to submit the report by Friday at 5pm"
Assistant: I'll create a task for that with a deadline.
[create_task: title="Submit report", dueDate="2026-01-31", dueTime="17:00", isTimeSensitive=true, priority="high"]`,

  food: `User: "I had 2 eggs and a slice of toast for breakfast"
Assistant: I'll log that for you.
[log_food: mealType="breakfast", foods=[{name: "eggs", quantity: 2, unit: "pieces"}, {name: "toast", quantity: 1, unit: "slice"}]]`,

  multi_intent: `User: "Add a note that John recommended the book 1984, and remind me to buy it tomorrow"
Assistant: I'll save the note and set a reminder.
[create_note: title="Book Recommendation", content="John recommended 1984", tags=["books", "recommendations"]]
[set_reminder: title="Buy book: 1984", scheduledFor="2026-01-30T10:00:00Z"]`,
};

/**
 * Build context-aware prompt with conversation history
 */
export function buildPrompt(userPreferences?: Record<string, unknown>): string {
  let prompt = SYSTEM_PROMPT;

  // Add user preferences if available
  if (userPreferences) {
    prompt += `\n\n**User Preferences:**\n`;
    if (userPreferences.dietGoals) {
      prompt += `- Diet goals: ${JSON.stringify(userPreferences.dietGoals)}\n`;
    }
    if (userPreferences.timezone) {
      prompt += `- Timezone: ${userPreferences.timezone}\n`;
    }
  }

  return prompt;
}
