# Testing Phase 2: AI Chat Integration

## Backend Testing

### 1. Test API Endpoints

Start the backend server:

```bash
cd backend
npm run dev
```

### 2. Test Conversation Creation

```bash
# Get authentication token first
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "your@email.com", "password": "yourpassword"}'

# Save the JWT token from response

# Create a conversation
curl -X POST http://localhost:3000/api/v1/conversations \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json"
```

### 3. Test AI Chat

```bash
# Send a message
curl -X POST http://localhost:3000/api/v1/conversations/{CONVERSATION_ID}/messages \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"content": "Create a task to finish the project by Friday"}'
```

Expected response should include:

- User message
- AI assistant message
- Tool execution results (created task)

---

## Flutter Testing

### 1. Generate Freezed Models

```bash
cd app
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate:

- `message.freezed.dart`
- `message.g.dart`
- `conversation.freezed.dart`
- `conversation.g.dart`

### 2. Update API Configuration

In `lib/features/chat/providers/conversation_provider.dart`:

```dart
// Update baseURL to your backend
final dio = Dio(BaseOptions(
  baseURL: 'http://localhost:3000/api/v1',  // or your server IP
  // ...
));

// Add your JWT token
dio.interceptors.add(InterceptorsWrapper(
  onRequest: (options, handler) {
    options.headers['Authorization'] = 'Bearer YOUR_JWT_TOKEN';
    return handler.next(options);
  },
));
```

### 3. Run the App

```bash
flutter run
```

Or for web:

```bash
flutter run -d chrome
```

### 4. Test Chat Flow

1. Open the app
2. Navigate to chat screen (you may need to add navigation)
3. Create a new conversation
4. Send test messages:
   - "Create a note about team meeting tomorrow"
   - "Add a task to submit report by Friday 5pm"
   - "Log 2 eggs for breakfast"

5. Verify:
   - Messages appear in chat
   - AI responds
   - Tool actions are indicated
   - Typing indicator shows while AI thinks

---

## Troubleshooting

### Backend Issues

**Problem**: OpenRouter API errors

```
Solution: Check your API key in .env file
Verify: OPENROUTER_API_KEY is set correctly
```

**Problem**: CORS errors from Flutter web

```
Solution: Update CORS_ORIGIN in backend .env
Set to: http://localhost:* or your Flutter web port
```

### Flutter Issues

**Problem**: Build errors after code generation

```bash
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

**Problem**: Network errors (Connection refused)

```
- Check backend is running on port 3000
- For Android emulator, use 10.0.2.2:3000 instead of localhost:3000
- For iOS simulator, localhost:3000 should work
- For physical device, use your computer's IP address
```

**Problem**: Authentication errors

```
- Implement proper auth flow (login screen)
- Save JWT token to secure storage
- Add token to all API requests
```

---

## Manual Testing Checklist

- [ ] Create new conversation
- [ ] Send simple message
- [ ] Send message requesting note creation
- [ ] Send message requesting task creation
- [ ] Send message requesting food logging
- [ ] Verify auto-scroll works
- [ ] Test scroll-to-bottom FAB
- [ ] Delete conversation with confirmation
- [ ] Pull to refresh conversation list
- [ ] Check empty states display correctly
- [ ] Verify error states with retry button
- [ ] Test typing indicator animation
- [ ] Verify markdown rendering in messages
- [ ] Check timestamp formatting
- [ ] Verify action indicators show

---

## Next Phase

Once Phase 2 is tested and working:

- **Phase 3**: User Profile & Settings
- **Phase 4**: Task Management UI
- **Phase 5**: Diet Tracking UI
- **Phase 6**: Notes Management UI
