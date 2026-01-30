# GoalMate Development Guide

## Overview

GoalMate is an AI-powered personal assistant for unified note-taking, task management, and diet tracking. This guide covers the development setup and workflows.

## Prerequisites

- **Node.js:** v18.0.0 or higher
- **Flutter SDK:** Latest stable (for mobile app)
- **PostgreSQL:** v14 or higher
- **Redis:** v6 or higher
- **Git:** Latest version

## Project Structure

```
goalmate/
  app/                    # Flutter mobile application
  backend/                # Node.js + Express API
  docs/                   # Documentation
  DEVELOPMENT_PHASES/     # Phase-by-phase development guides
  README.md               # Project overview
  TECHNICAL_SPECIFICATION.md # Detailed technical spec
```

## Quick Start

### Backend Setup

1. Navigate to the backend directory:

   ```bash
   cd backend
   ```

2. Install dependencies:

   ```bash
   npm install
   ```

3. Copy environment file and configure:

   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

4. Generate Prisma client:

   ```bash
   npm run db:generate
   ```

5. Start development server:
   ```bash
   npm run dev
   ```

### Flutter App Setup

1. Navigate to the app directory:

   ```bash
   cd app
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Available Scripts (Backend)

| Command                 | Description                              |
| ----------------------- | ---------------------------------------- |
| `npm run dev`           | Start development server with hot reload |
| `npm run build`         | Build TypeScript to JavaScript           |
| `npm run start`         | Start production server                  |
| `npm run lint`          | Run ESLint                               |
| `npm run lint:fix`      | Fix ESLint issues                        |
| `npm run format`        | Format code with Prettier                |
| `npm run test`          | Run tests in watch mode                  |
| `npm run test:run`      | Run tests once                           |
| `npm run test:coverage` | Run tests with coverage                  |
| `npm run db:generate`   | Generate Prisma client                   |
| `npm run db:push`       | Push schema to database                  |
| `npm run db:migrate`    | Run database migrations                  |
| `npm run db:studio`     | Open Prisma Studio                       |

## Code Style

- **TypeScript:** Strict mode enabled
- **Linting:** ESLint with TypeScript strict rules
- **Formatting:** Prettier with 2-space indentation
- **No emojis:** Professional application - no emojis in UI or documentation

## API Structure

All API endpoints follow the pattern: `/api/v1/{resource}`

### Standard Response Format

```json
{
  "success": true,
  "data": { ... },
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 100
  }
}
```

### Error Response Format

```json
{
  "success": false,
  "error": {
    "message": "Error description",
    "code": "ERROR_CODE"
  }
}
```

## Testing

Tests use Vitest with the following conventions:

- Test files: `*.test.ts` or `*.spec.ts`
- Located alongside source files
- Coverage reports in `coverage/` directory

## Git Workflow

1. Create feature branch from `main`
2. Make changes and commit
3. Open pull request
4. Code review and merge

## Environment Variables

See `.env.example` for all required and optional environment variables.

## Third-Party Services

- **Anthropic Claude:** AI conversation processing
- **OpenFoodFacts:** Nutritional data lookup
- **Deepgram/Whisper:** Voice transcription
- **Firebase:** Push notifications
