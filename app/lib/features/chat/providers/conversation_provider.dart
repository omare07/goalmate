import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../data/repositories/conversation_repository.dart';
import '../../../data/models/conversation.dart';
import '../../../data/models/message.dart';
import '../../../config/app_config.dart';
import '../../../data/mock_app_data.dart';

// Token key constant
const _tokenKey = 'auth_token';

// Secure storage for token access
final _secureStorage = const FlutterSecureStorage();

// Dio provider with auth support
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: 'http://10.0.2.2:3000/api/v1', // Android emulator localhost
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  // Add auth interceptor
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await _secureStorage.read(key: _tokenKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    },
    onError: (error, handler) async {
      // Handle 401 by clearing auth state
      if (error.response?.statusCode == 401) {
        await _secureStorage.delete(key: _tokenKey);
      }
      return handler.next(error);
    },
  ));

  return dio;
});

// Repository provider
final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ConversationRepository(
    dio: dio,
    baseUrl: 'http://10.0.2.2:3000/api/v1',
  );
});

// Conversations list provider
final conversationsProvider = FutureProvider<List<Conversation>>((ref) async {
  if (AppConfig.forceMockData) {
    if (AppConfig.enableLogging) {
      print('⚠️ Using mock conversations data (forceMockData enabled)');
    }
    return MockAppData.getMockConversations();
  }
  
  final repository = ref.watch(conversationRepositoryProvider);
  return repository.getConversations();
});

// Active conversation provider
final activeConversationIdProvider = StateProvider<String?>((ref) => null);

// Single conversation provider
final conversationProvider = FutureProvider.family<Conversation, String>((ref, id) async {
  if (AppConfig.forceMockData) {
    final conversations = MockAppData.getMockConversations();
    return conversations.firstWhere((c) => c.id == id, orElse: () => throw Exception('Conversation not found'));
  }

  final repository = ref.watch(conversationRepositoryProvider);
  return repository.getConversation(id);
});

// Messages provider for a conversation
final messagesProvider = FutureProvider.family<List<Message>, String>((ref, conversationId) async {
  if (AppConfig.forceMockData) {
    return MockAppData.getMockMessages(conversationId);
  }

  final repository = ref.watch(conversationRepositoryProvider);
  return repository.getMessages(conversationId);
});

// Chat state provider for sending messages
class ChatStateNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>?>> {
  final ConversationRepository repository;

  ChatStateNotifier(this.repository) : super(const AsyncValue.data(null));

  Future<void> sendMessage(String conversationId, String content) async {
    state = const AsyncValue.loading();
    
    if (AppConfig.forceMockData) {
      // Small delay to simulate network
      await Future.delayed(const Duration(milliseconds: 500));
      state = AsyncValue.data({
        'success': true,
        'message': Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          conversationId: conversationId,
          role: 'user',
          content: content,
          createdAt: DateTime.now(),
        ).toJson(),
      });
      return;
    }

    state = await AsyncValue.guard(() async {
      return await repository.sendMessage(conversationId, content);
    });
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final chatStateProvider = StateNotifierProvider<ChatStateNotifier, AsyncValue<Map<String, dynamic>?>>((ref) {
  final repository = ref.watch(conversationRepositoryProvider);
  return ChatStateNotifier(repository);
});

// Typing indicator provider
final isTypingProvider = StateProvider<bool>((ref) => false);

// Message input controller provider
final messageInputProvider = StateProvider<String>((ref) => '');
