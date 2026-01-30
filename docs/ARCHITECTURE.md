# GoalMate Architecture

## System Overview

```
+------------------+     +------------------+     +------------------+
|                  |     |                  |     |                  |
|   Flutter App    |<--->|   Node.js API    |<--->|   PostgreSQL     |
|   (iOS/Android)  |     |   (Express)      |     |   Database       |
|                  |     |                  |     |                  |
+------------------+     +------------------+     +------------------+
                               |     |
                               v     v
                    +----------+     +----------+
                    |  Redis   |     | Anthropic|
                    |  Cache   |     |  Claude  |
                    +----------+     +----------+
```

## Component Architecture

### Mobile App (Flutter)

```
app/
  lib/
    main.dart              # App entry point
    app.dart               # App configuration
    core/
      theme/               # Design system, colors, typography
      constants/           # App constants
      utils/               # Utility functions
      extensions/          # Dart extensions
    config/
      router.dart          # Navigation routes
      environment.dart     # Environment config
    data/
      models/              # Data models
      repositories/        # Data access layer
      datasources/         # Local and remote data sources
    services/
      api/                 # API client
      storage/             # Local storage
      audio/               # Voice recording
    features/
      dashboard/           # Home/Dashboard feature
      chat/                # AI Chat interface
      notes/               # Notes management
      tasks/               # Task management
      diet/                # Diet tracking
      settings/            # Settings
    widgets/               # Shared widgets
```

### Backend (Node.js)

```
backend/
  src/
    index.ts              # Server entry point
    app.ts                # Express app configuration
    config/               # Environment and database config
    routes/               # API route handlers
    services/             # Business logic
    middleware/           # Express middleware
    lib/                  # External service clients
    utils/                # Utility functions
    types/                # TypeScript types
  prisma/
    schema.prisma         # Database schema
```

## Data Flow

### User Input Processing

1. User provides voice or text input
2. Flutter app sends to backend API
3. Backend routes to AI service (Claude)
4. AI interprets intent and extracts data
5. Backend stores data in appropriate tables
6. Response sent back to Flutter app
7. UI updates to reflect changes

### Food Logging Flow

1. User says/types food entry
2. AI extracts food items and quantities
3. Backend checks local food history
4. If not found, queries OpenFoodFacts
5. If still not found, uses web search
6. Nutritional data calculated and stored
7. Daily totals updated
8. Confirmation shown to user

## Database Schema

### Core Entities

- **User:** Account information and preferences
- **Note:** Text notes with AI-generated tags
- **Task:** Tasks with due dates and notifications
- **FoodItem:** Food nutritional information
- **MealLog:** Logged meals with food items
- **Conversation:** AI chat history
- **Message:** Individual chat messages
- **Notification:** Scheduled notifications

### Relationships

- User → Notes (1:many)
- User → Tasks (1:many)
- User → MealLogs (1:many)
- User → Conversations (1:many)
- MealLog → MealLogItems (1:many)
- MealLogItem → FoodItem (many:1)
- Note ↔ Task (many:many)

## Security

- JWT-based authentication
- Password hashing with bcrypt
- Rate limiting on all endpoints
- CORS configuration
- Helmet security headers
- Input validation and sanitization

## Caching Strategy

- Redis for session storage
- Frequently accessed food items cached
- AI responses cached when appropriate
- User preferences cached client-side

## Technology Decisions

| Component | Technology        | Rationale                            |
| --------- | ----------------- | ------------------------------------ |
| Mobile    | Flutter           | Cross-platform, native performance   |
| State     | Riverpod          | Type-safe, testable state management |
| Backend   | Node.js + Express | Fast development, good ecosystem     |
| Database  | PostgreSQL        | Robust, full-text search             |
| Cache     | Redis             | Fast, supports job queues            |
| AI        | Claude            | Best natural language understanding  |
| Auth      | JWT               | Stateless, scalable                  |
