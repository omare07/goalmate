import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';
part 'message.g.dart';

@freezed
class Message with _$Message {
  const factory Message({
    required String id,
    required String conversationId,
    required String role, // 'user' or 'assistant'
    required String content,
    String? intent,
    Map<String, dynamic>? entities,
    @Default([]) List<String> actionsTaken,
    int? tokensUsed,
    String? audioUrl,
    required DateTime createdAt,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);
}
