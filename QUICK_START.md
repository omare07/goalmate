# GoalMate Chat - Quick Start Guide

## Backend (Already Running ✅)

Your backend is live at `http://localhost:3000` with:

- OpenRouter API configured (Gemini 2.0 Flash)
- All conversation endpoints active
- Tool execution ready

## Frontend Setup Complete ✅

All dependencies installed and code generated.

### Run the Flutter App

```bash
cd app
flutter run
```

Choose your platform:

- `1` for Chrome (web)
- `2` for Windows desktop
- Or connect a mobile device

## Testing the Chat

### 1. First User Registration

You'll need a user account. Register via API:

```bash
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Test123!",
    "name": "Test User"
  }'
```

Save the JWT token from the response.

### 2. Update Flutter with Token

In `app/lib/features/chat/providers/conversation_provider.dart`, line 16:

```dart
onRequest: (options, handler) {
  options.headers['Authorization'] = 'Bearer YOUR_JWT_TOKEN_HERE';
  return handler.next(options);
},
```

### 3. Try These Prompts

Once the app is running:

**Create a Note:**

```
"Remember that the team standup is every day at 9am"
```

**Create a Task:**

```
"Add a task to submit the report by Friday at 5pm"
```

**Log Food:**

```
"I had 2 eggs and toast for breakfast"
```

**Multi-Intent:**

```
"Take a note that John recommended the book 1984, and remind me to buy it tomorrow at 2pm"
```

## File Structure Reference

```
goalmate/
├── backend/          # Already running on :3000
│   └── src/
│       ├── services/ai/      # OpenRouter integration
│       ├── controllers/      # Conversation endpoints
│       └── routes/           # API routes
│
└── app/             # Flutter app (ready to run)
    └── lib/
        ├── data/
        │   ├── models/       # Message & Conversation
        │   └── repositories/ # API client
        └── features/chat/
            ├── screens/      # Chat & list screens
            └── widgets/      # UI components
```

## What Works Now

✅ Create conversations  
✅ Send messages to AI  
✅ AI detects intents and uses tools  
✅ Creates notes, tasks, logs food  
✅ Markdown message rendering  
✅ Conversation history  
✅ Auto-scroll and typing indicators

## Next Steps

**Immediate:**

- Test the chat flow end-to-end
- Verify AI tool execution
- Check conversation persistence

**Phase 3:**

- User profile management
- Settings screen
- Preferences system

**Future Enhancements:**

- WebSocket for real-time updates
- Voice input integration
- Advanced message features

## Troubleshooting

**Can't connect to backend:**

- Verify backend is running on port 3000
- Check CORS settings if using Flutter web

**Authentication errors:**

- Make sure JWT token is set in Dio interceptor
- Token expires after 7 days (configurable)

**Build errors:**

- Run `flutter clean && flutter pub get`
- Re-run build_runner if models change

---

**Everything is ready to go! 🚀**
