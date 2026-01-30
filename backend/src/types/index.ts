// Common TypeScript types for the API

// Standard API response wrapper
export interface ApiResponse<T = unknown> {
  success: boolean;
  data?: T;
  error?: {
    message: string;
    code?: string;
  };
  meta?: {
    page?: number;
    limit?: number;
    total?: number;
    hasMore?: boolean;
  };
}

// Pagination parameters
export interface PaginationParams {
  page?: number;
  limit?: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

// User types (placeholder for auth system)
export interface User {
  id: string;
  email: string;
  name: string;
  createdAt: Date;
  updatedAt: Date;
}

// Note types
export interface Note {
  id: string;
  userId: string;
  title: string;
  content: string;
  tags: string[];
  category?: string;
  isPinned: boolean;
  isArchived: boolean;
  createdAt: Date;
  updatedAt: Date;
}

// Task types
export interface Task {
  id: string;
  userId: string;
  title: string;
  description?: string;
  priority: 'low' | 'medium' | 'high';
  status: 'pending' | 'in_progress' | 'completed';
  dueDate?: Date;
  dueTime?: string;
  isTimeSensitive: boolean;
  isRecurring: boolean;
  recurringPattern?: string;
  tags: string[];
  linkedNoteIds: string[];
  createdAt: Date;
  updatedAt: Date;
  completedAt?: Date;
}

// Food and meal types
// Food and meal types
export interface FoodItem {
  id: string;
  name: string;
  brand?: string | null;
  servingSize: number;
  servingUnit: string;
  calories: number;
  protein: number;
  carbohydrates: number;
  fat: number;
  fiber?: number | null;
  sodium?: number | null;
  source: string; // was 'manual' | ...
  sourceUrl?: string | null;
  createdAt: Date;
  updatedAt: Date;
}

export interface MealLog {
  id: string;
  userId: string;
  mealType: string; // was 'breakfast' | ...
  items: MealLogItem[];
  totalCalories: number;
  totalProtein: number;
  totalCarbohydrates: number;
  totalFat: number;
  loggedAt: Date;
  notes?: string | null;
  createdAt: Date;
  updatedAt: Date;
}

export interface MealLogItem {
  foodItemId: string;
  foodItem?: FoodItem;
  servings: number;
  calories: number;
  protein: number;
  carbohydrates: number;
  fat: number;
}

// Diet goals
export interface DietGoals {
  userId: string;
  dailyCalories: number;
  proteinGrams: number;
  carbohydratesGrams: number;
  fatGrams: number;
  fiberGrams?: number | null;
  sodiumMg?: number | null;
  waterMl?: number | null;
}

// Conversation types
export interface Conversation {
  id: string;
  userId: string;
  messages: Message[];
  createdAt: Date;
  updatedAt: Date;
}

export interface Message {
  id: string;
  role: 'user' | 'assistant';
  content: string;
  metadata?: MessageMetadata;
  createdAt: Date;
}

export interface MessageMetadata {
  intent?: string;
  entities?: Record<string, unknown>;
  actionsTaken?: string[];
}
