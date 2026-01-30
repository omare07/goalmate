import 'package:dio/dio.dart';
import '../models/conversation.dart';
import '../models/message.dart';

class ConversationRepository {
  final Dio _dio;
  final String baseUrl;

  ConversationRepository({
    required Dio dio,
    required this.baseUrl,
  }) : _dio = dio;

  /// Create a new conversation
  Future<Conversation> createConversation({String? title}) async {
    try {
      final response = await _dio.post(
        '$baseUrl/conversations',
        data: {'title': title},
      );

      if (response.data['success'] == true) {
        return Conversation.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to create conversation');
      }
    } catch (e) {
      throw Exception('Error creating conversation: $e');
    }
  }

  /// Get all conversations for the user
  Future<List<Conversation>> getConversations() async {
    try {
      final response = await _dio.get('$baseUrl/conversations');

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => Conversation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch conversations');
      }
    } catch (e) {
      throw Exception('Error fetching conversations: $e');
    }
  }

  /// Get a single conversation by ID
  Future<Conversation> getConversation(String conversationId) async {
    try {
      final response = await _dio.get('$baseUrl/conversations/$conversationId');

      if (response.data['success'] == true) {
        return Conversation.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch conversation');
      }
    } catch (e) {
      throw Exception('Error fetching conversation: $e');
    }
  }

  /// Delete a conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      final response = await _dio.delete('$baseUrl/conversations/$conversationId');

      if (response.data['success'] != true) {
        throw Exception('Failed to delete conversation');
      }
    } catch (e) {
      throw Exception('Error deleting conversation: $e');
    }
  }

  /// Get messages for a conversation
  Future<List<Message>> getMessages(
    String conversationId, {
    int? limit,
    String? before,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (limit != null) queryParams['limit'] = limit;
      if (before != null) queryParams['before'] = before;

      final response = await _dio.get(
        '$baseUrl/conversations/$conversationId/messages',
        queryParameters: queryParams,
      );

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => Message.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch messages');
      }
    } catch (e) {
      throw Exception('Error fetching messages: $e');
    }
  }

  /// Send a message and get AI response
  Future<Map<String, dynamic>> sendMessage(
    String conversationId,
    String content,
  ) async {
    try {
      final response = await _dio.post(
        '$baseUrl/conversations/$conversationId/messages',
        data: {'content': content},
      );

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }
}
