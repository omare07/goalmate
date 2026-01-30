NO EMOJIS - This is a professional application. Do not include any emojis in the UI, documentation, or user-facing content.

# GoalMate

**GoalMate** is an AI-powered personal assistant application for unified note-taking, task management, and diet tracking with a conversational voice and text interface.

**Website:** [goalmate.ai](https://goalmate.ai)

---

## Overview

GoalMate combines three essential productivity and health management features into a single, intelligent platform:

1. **Notes** - Intelligent note-taking with AI categorization and tagging
2. **Tasks** - Natural language task creation with smart notifications
3. **Diet Tracking** - Comprehensive nutrition logging with automatic food lookup

All features are accessible through a conversational AI interface that understands both voice and text input, automatically categorizing and organizing information.

---

## Key Features

### Conversational AI Interface

- Natural language interaction via voice or text
- AI-powered intent detection and categorization
- Context-aware conversations with memory
- Multi-intent detection (handle multiple requests in one input)
- Automatic data extraction and organization

### Task Management

- Natural language task creation
- Intelligent date/time parsing (relative and absolute)
- Time-sensitive tasks with custom notifications
- Recurring task support
- Priority levels and categorization
- Task-note linking
- Multiple views: Today, Upcoming, All Tasks, Completed
- Calendar integration (future)

### Notes System

- Voice and text note creation
- AI-powered automatic categorization
- Smart tag generation from content
- Full-text search with filters
- Entity extraction (people, places, topics)
- Related notes suggestions
- Rich markdown support
- Archive and organization features

### Diet Tracking

- Voice and text food logging
- Intelligent food parsing and portion recognition
- Automatic nutritional lookup from multiple sources:
  - Local food history database
  - OpenFoodFacts API
  - Web search with AI interpretation
- Calorie and macro tracking (protein, carbs, fat)
- Micronutrient tracking
- Meal timing suggestions based on patterns
- Food history database for quick logging
- Goal setting and progress tracking
- Analytics and trend visualization

### Voice Integration

- High-accuracy speech-to-text
- Real-time transcription
- Hands-free operation
- Optional text-to-speech responses
- Voice commands throughout the app

### Notifications & Reminders

- Time-sensitive task alerts
- Meal timing reminders
- Daily summaries
- Customizable notification sounds
- Quiet hours support
- Multiple channels (in-app, push, email)

### Analytics & Insights

- Productivity tracking and trends
- Diet adherence and nutrient analysis
- AI-generated weekly summaries
- Habit formation detection
- Cross-feature correlation insights
- Streak tracking and achievements

---

## User Flow

1. **User Input** → Voice or text communication with AI
2. **AI Processing** → Intent detection, data extraction, categorization
3. **Data Storage** → Information saved to appropriate section (notes, tasks, meals)
4. **Confirmation** → User sees what was saved with option to edit
5. **Management** → User can view, edit, and organize via dedicated pages
6. **Notifications** → Smart reminders and alerts based on user preferences
7. **Analytics** → Insights and trends across all features

---

## Technical Architecture

### Mobile App (Primary)

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod or Provider
- **Charts:** fl_chart for data visualization
- **Local Storage:** Hive or SQLite for offline data
- **Platforms:** iOS and Android

### Web App (Future Enhancement)

- **Framework:** React with TypeScript (or Flutter Web)
- **Styling:** Tailwind CSS + shadcn/ui components
- **State Management:** Zustand
- **PWA:** Service workers for offline support

### Backend

- **Runtime:** Node.js (Express) or Bun
- **Language:** TypeScript
- **Database:** PostgreSQL with full-text search
- **Cache:** Redis for performance
- **ORM:** Prisma or Drizzle
- **Authentication:** Clerk or Supabase Auth
- **Job Queue:** BullMQ for background tasks

### AI & APIs

- **Primary AI:** Anthropic Claude Sonnet 4.5 for conversational intelligence
- **Food Data:** OpenFoodFacts API, USDA FoodData Central
- **Web Search:** Claude's native search or SerpAPI
- **Voice:** Deepgram or OpenAI Whisper for STT, ElevenLabs/OpenAI for TTS

### Infrastructure

- **Frontend Hosting:** Vercel, Netlify, or Cloudflare Pages
- **Backend Hosting:** Railway, Render, or Fly.io
- **Database:** Supabase, Neon, or managed PostgreSQL
- **Monitoring:** Sentry for errors, PostHog for analytics
- **CI/CD:** GitHub Actions

---

## Core Pages & Navigation

### Dashboard/Home

Central hub showing daily snapshot, quick stats, and upcoming items

### Chat Interface

Primary interaction point with conversational AI

### Notes Section

Browse, search, and manage all notes

### Task Manager

View and organize tasks across multiple views

### Diet Tracker

Daily nutrition tracking, food history, and meal logging

### Analytics Dashboard

Insights, trends, and AI-generated summaries

### Settings

User preferences, notification settings, goals, and account management

### Search

Global search across all features

---

## Data Privacy & Security

- End-to-end HTTPS encryption
- Secure authentication
- GDPR and CCPA compliant
- Data export capabilities
- Account deletion with data purge
- Privacy-preserving analytics
- User data control

---

## Mobile App (Flutter)

GoalMate is built as a native mobile app with Flutter, providing:

- Native iOS and Android experience
- Smooth 60fps animations
- Push notifications
- Offline functionality with local database
- Fast, native performance

### Future: Web App

A web version (React PWA or Flutter Web) will be developed after mobile app launch.

---

## Future Enhancements

- Native mobile apps (React Native)
- Photo-based food logging
- Barcode scanning for food items
- Calendar sync (Google, Apple, Outlook)
- Health app integration (Apple Health, Google Fit)
- Smart home voice assistant integration
- Meal planning and recipe suggestions
- Collaboration features (family accounts)
- Gamification (achievements, challenges)

---

## Getting Started

See `/DEVELOPMENT_PHASES/` directory for the complete development roadmap broken down into 12 phases.

For detailed technical specifications, see `TECHNICAL_SPECIFICATION.md`.

---

## Project Status

Current Phase: Pre-Development Planning  
Target Launch: TBD

---

## License

Copyright (c) 2026 GoalMate. All rights reserved.

---

## Contact

Support: support@goalmate.ai  
Website: https://goalmate.ai
