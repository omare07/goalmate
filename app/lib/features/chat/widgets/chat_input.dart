import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/features/chat/providers/conversation_provider.dart';
import 'package:goalmate_app/widgets/voice_button.dart';
import 'package:goalmate_app/widgets/voice_recording_overlay.dart';
import 'package:goalmate_app/widgets/voice_transcription_editor.dart';
import 'package:goalmate_app/services/voice_service.dart';

class ChatInput extends ConsumerStatefulWidget {
  final String conversationId;

  const ChatInput({
    super.key,
    required this.conversationId,
  });

  @override
  ConsumerState<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends ConsumerState<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isComposing = false;

  // Quick action suggestions
  static const List<QuickAction> _quickActions = [
    QuickAction(label: 'Add note', icon: Icons.note_add_outlined, prompt: 'Take a note: '),
    QuickAction(label: 'Create task', icon: Icons.task_alt_outlined, prompt: 'Create a task to '),
    QuickAction(label: 'Log food', icon: Icons.restaurant_outlined, prompt: 'I had '),
    QuickAction(label: 'Set reminder', icon: Icons.alarm_outlined, prompt: 'Remind me to '),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_controller.text.trim().isEmpty) return;

    final content = _controller.text.trim();
    _controller.clear();
    setState(() => _isComposing = false);

    // Send message
    ref.read(chatStateProvider.notifier).sendMessage(
          widget.conversationId,
          content,
        );

    // Refresh messages
    ref.invalidate(messagesProvider(widget.conversationId));
  }

  void _handleQuickAction(QuickAction action) {
    _controller.text = action.prompt;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    _focusNode.requestFocus();
    setState(() => _isComposing = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chatState = ref.watch(chatStateProvider);
    final isLoading = chatState.isLoading;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Quick action chips
        if (!_isComposing && _controller.text.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickActions.map((action) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: Icon(action.icon, size: 18),
                      label: Text(action.label),
                      onPressed: isLoading ? null : () => _handleQuickAction(action),
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      side: BorderSide.none,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

        // Input area
        Container(
          padding: EdgeInsets.only(
            left: 8,
            right: 8,
            top: 8,
            bottom: MediaQuery.of(context).viewInsets.bottom + 8,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Text input
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      maxLines: null,
                      enabled: !isLoading,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: isLoading ? 'Thinking...' : 'Message GoalMate...',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (text) {
                        setState(() {
                          _isComposing = text.trim().isNotEmpty;
                        });
                      },
                      onSubmitted: (_) => _handleSubmit(),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Voice input button
                if (!_isComposing)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: VoiceButton(
                      size: 48,
                      onTranscriptionComplete: () {
                        final voiceState = ref.read(voiceProvider);
                        if (voiceState.transcription != null) {
                          _showTranscriptionEditor(voiceState.transcription!);
                        }
                      },
                    ),
                  ),

                // Send button
                Container(
                  decoration: BoxDecoration(
                    color: _isComposing && !isLoading
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          icon: Icon(
                            Icons.send,
                            color: _isComposing
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          onPressed: _isComposing ? _handleSubmit : null,
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showTranscriptionEditor(String text) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceTranscriptionEditor(
        initialText: text,
        onConfirm: (editedText) {
          Navigator.pop(context);
          _controller.text = editedText;
          setState(() => _isComposing = true);
          _handleSubmit();
        },
        onCancel: () {
          Navigator.pop(context);
          ref.read(voiceProvider.notifier).reset();
        },
      ),
    );
  }
}

class QuickAction {
  final String label;
  final IconData icon;
  final String prompt;

  const QuickAction({
    required this.label,
    required this.icon,
    required this.prompt,
  });
}
