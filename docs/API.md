# GoalMate API Documentation

## Base URL

```
Development: http://localhost:3000/api/v1
Production: https://api.goalmate.ai/api/v1
```

## Authentication

All protected endpoints require a Bearer token in the Authorization header:

```
Authorization: Bearer <jwt_token>
```

## Response Format

### Success Response

```json
{
  "success": true,
  "data": { ... },
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 100,
    "hasMore": true
  }
}
```

### Error Response

```json
{
  "success": false,
  "error": {
    "message": "Human-readable error message",
    "code": "ERROR_CODE"
  }
}
```

## Error Codes

| Code                | HTTP Status | Description              |
| ------------------- | ----------- | ------------------------ |
| VALIDATION_ERROR    | 400         | Invalid request data     |
| UNAUTHORIZED        | 401         | Authentication required  |
| FORBIDDEN           | 403         | Insufficient permissions |
| NOT_FOUND           | 404         | Resource not found       |
| RATE_LIMIT_EXCEEDED | 429         | Too many requests        |
| INTERNAL_ERROR      | 500         | Server error             |

## Endpoints

### Health Check

#### GET /health

Check API health status.

**Response:**

```json
{
  "success": true,
  "data": {
    "status": "healthy",
    "timestamp": "2026-01-28T21:00:00.000Z",
    "uptime": 3600,
    "version": "1.0.0",
    "services": {
      "server": "up",
      "database": "up",
      "redis": "up"
    }
  }
}
```

### Authentication (Planned)

#### POST /auth/register

Register a new user account.

#### POST /auth/login

Authenticate and receive JWT token.

#### POST /auth/refresh

Refresh expired JWT token.

#### POST /auth/logout

Invalidate current JWT token.

### Users (Planned)

#### GET /users/me

Get current user profile.

#### PATCH /users/me

Update current user profile.

#### GET /users/me/preferences

Get user preferences.

#### PATCH /users/me/preferences

Update user preferences.

### Notes (Planned)

#### GET /notes

List user notes with pagination.

#### POST /notes

Create a new note.

#### GET /notes/:id

Get note by ID.

#### PATCH /notes/:id

Update note.

#### DELETE /notes/:id

Delete note.

### Tasks (Planned)

#### GET /tasks

List user tasks with filters.

#### POST /tasks

Create a new task.

#### GET /tasks/:id

Get task by ID.

#### PATCH /tasks/:id

Update task.

#### DELETE /tasks/:id

Delete task.

#### PATCH /tasks/:id/complete

Mark task as complete.

### Meals (Planned)

#### GET /meals

List meal logs for a date range.

#### POST /meals

Log a new meal.

#### GET /meals/:id

Get meal log by ID.

#### PATCH /meals/:id

Update meal log.

#### DELETE /meals/:id

Delete meal log.

### Foods (Planned)

#### GET /foods

Search food items.

#### POST /foods

Create custom food item.

#### GET /foods/:id

Get food item by ID.

#### PATCH /foods/:id

Update food item.

### Conversations (Planned)

#### POST /conversations

Create new conversation.

#### GET /conversations/:id

Get conversation with messages.

#### POST /conversations/:id/messages

Send message to conversation.

### Analytics (Planned)

#### GET /analytics/diet

Get diet analytics for date range.

#### GET /analytics/tasks

Get task completion analytics.

#### GET /analytics/summary

Get AI-generated weekly summary.

## Rate Limiting

- 100 requests per minute for most endpoints
- 10 requests per minute for AI-powered endpoints
- 5 requests per minute for authentication endpoints

## Pagination

List endpoints support pagination:

```
GET /notes?page=1&limit=20&sortBy=createdAt&sortOrder=desc
```

## Filtering

List endpoints support filtering:

```
GET /tasks?status=pending&priority=high&dueDate=2026-01-30
GET /notes?tags=work,important&search=meeting
GET /meals?mealType=breakfast&date=2026-01-28
```
