import 'package:flutter/material.dart';
import 'dart:math' as math;

/// A simple waveform visualization widget for voice recording
class VoiceWaveform extends StatefulWidget {
  final double amplitude;
  final bool isRecording;
  final Color color;

  const VoiceWaveform({
    super.key,
    required this.amplitude,
    required this.isRecording,
    this.color = Colors.blue,
  });

  @override
  State<VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<VoiceWaveform> with SingleTickerProviderStateMixin {
  final List<double> _bars = List.filled(30, 0.1);
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(VoiceWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording) {
      // Add new amplitude to bars
      setState(() {
        _bars.removeAt(0);
        // Normalize amplitude (usually -160 to 0) to 0.0 - 1.0
        double normalized = (widget.amplitude + 160) / 160;
        normalized = normalized.clamp(0.1, 1.0);
        _bars.add(normalized);
      });
    } else if (oldWidget.isRecording && !widget.isRecording) {
      // Reset bars when recording stops
      setState(() {
        _bars.fillRange(0, _bars.length, 0.1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _bars.map((height) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            margin: const EdgeInsets.symmetric(horizontal: 1),
            width: 3,
            height: height * 40,
            decoration: BoxDecoration(
              color: widget.color.withOpacity(widget.isRecording ? 1.0 : 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }).toList(),
      ),
    );
  }
}
