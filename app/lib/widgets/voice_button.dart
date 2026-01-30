import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/services/voice_service.dart';

/// Voice input button widget
class VoiceButton extends ConsumerStatefulWidget {
  final VoidCallback? onTranscriptionComplete;
  final bool enabled;
  final double size;

  const VoiceButton({
    super.key,
    this.onTranscriptionComplete,
    this.enabled = true,
    this.size = 56.0,
  });

  @override
  ConsumerState<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends ConsumerState<VoiceButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceProvider);
    final voiceNotifier = ref.read(voiceProvider.notifier);

    final isRecording = voiceState.state == VoiceRecordingState.recording;
    final isProcessing = voiceState.state == VoiceRecordingState.processing;
    final hasError = voiceState.state == VoiceRecordingState.error;

    // Start/Stop animation based on recording state
    if (isRecording && !_pulseController.isAnimating) {
      _pulseController.repeat();
    } else if (!isRecording && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }

    // Handle transcription completion
    ref.listen<VoiceState>(voiceProvider, (previous, next) {
      if (next.transcription != null && next.transcription!.isNotEmpty) {
        widget.onTranscriptionComplete?.call();
      }
    });

    final normalizedAmplitude = (voiceState.amplitude + 160) / 160;
    final scale = isRecording ? 1.0 + (normalizedAmplitude * 0.1) : 1.0;

    return GestureDetector(
      onTap: widget.enabled && !isProcessing
          ? () async {
              if (isRecording) {
                await voiceNotifier.stopRecordingAndTranscribe();
              } else {
                await voiceNotifier.startRecording();
              }
            }
          : null,
      onLongPressStart: widget.enabled && !isProcessing
          ? (_) async {
              await voiceNotifier.startRecording();
            }
          : null,
      onLongPressEnd: widget.enabled && !isProcessing
          ? (_) async {
              await voiceNotifier.stopRecordingAndTranscribe();
            }
          : null,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _getButtonColor(context, isRecording, hasError),
            boxShadow: [
              BoxShadow(
                color: _getButtonColor(context, isRecording, hasError).withOpacity(isRecording ? 0.4 : 0.2),
                blurRadius: isRecording ? 20 : 10,
                spreadRadius: isRecording ? 5 : 0,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isRecording)
                ...List.generate(3, (index) {
                  return AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      final delay = index * 0.33;
                      double value = (_pulseAnimation.value + delay) % 1.0;
                      return Container(
                        width: widget.size + (40 * value),
                        height: widget.size + (40 * value),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.redAccent.withOpacity(1 - value),
                            width: 1.5,
                          ),
                        ),
                      );
                    },
                  );
                }),
              Icon(
                _getIcon(isRecording, isProcessing, hasError),
                color: Colors.white,
                size: widget.size * 0.4,
              ),
              if (isProcessing)
                SizedBox(
                  width: widget.size * 0.7,
                  height: widget.size * 0.7,
                  child: const CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getButtonColor(BuildContext context, bool isRecording, bool hasError) {
    if (hasError) return Colors.red;
    if (isRecording) return Colors.red.shade600;
    return Theme.of(context).primaryColor;
  }

  IconData _getIcon(bool isRecording, bool isProcessing, bool hasError) {
    if (hasError) return Icons.error_outline;
    if (isProcessing) return Icons.mic;
    if (isRecording) return Icons.stop;
    return Icons.mic;
  }
}
