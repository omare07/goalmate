import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import 'package:goalmate_app/services/voice_service.dart';
import 'package:goalmate_app/widgets/voice_waveform.dart';

/// Full-screen overlay shown during voice recording
class VoiceRecordingOverlay extends ConsumerStatefulWidget {
  const VoiceRecordingOverlay({super.key});

  @override
  ConsumerState<VoiceRecordingOverlay> createState() => _VoiceRecordingOverlayState();
}

class _VoiceRecordingOverlayState extends ConsumerState<VoiceRecordingOverlay> {
  
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceProvider);
    final voiceNotifier = ref.read(voiceProvider.notifier);

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Background blur
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: Colors.black.withOpacity(0.8),
            ),
          ),
          
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                
                // Audio Waveform
                VoiceWaveform(
                  amplitude: voiceState.amplitude,
                  isRecording: true,
                  color: Colors.redAccent,
                ),
                
                const SizedBox(height: 60),
                
                // Recording Timer
                Text(
                  _formatDuration(voiceState.recordingDuration),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 2,
                    fontFamily: 'monospace',
                  ),
                ),
                
                const SizedBox(height: 16),
                
                const Text(
                  "GoalMate is listening...",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                
                const Spacer(),
                
                // Instructions
                const Text(
                  "Release to finish • Tap background to cancel",
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
                
                const SizedBox(height: 40),
                
                // Cancel Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: OutlinedButton.icon(
                    onPressed: () => voiceNotifier.cancelRecording(),
                    icon: const Icon(Icons.close),
                    label: const Text("Cancel"),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white24),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
