import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:goalmate_app/features/diet/screens/food_recognition_results_screen.dart';
import 'package:goalmate_app/features/diet/screens/barcode_results_screen.dart';
import 'package:goalmate_app/widgets/voice_button.dart';
import 'package:goalmate_app/widgets/voice_recording_overlay.dart';
import 'package:goalmate_app/widgets/voice_transcription_editor.dart';
import 'package:goalmate_app/features/chat/providers/conversation_provider.dart';
import 'package:goalmate_app/services/voice_service.dart';

class FoodCameraScreen extends ConsumerStatefulWidget {
  const FoodCameraScreen({super.key});

  @override
  ConsumerState<FoodCameraScreen> createState() => _FoodCameraScreenState();
}

class _FoodCameraScreenState extends ConsumerState<FoodCameraScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isBarcodeMode = false;
  bool _isFlashOn = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _controller = CameraController(
      cameras[0],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isBarcodeMode = !_isBarcodeMode;
      if (_isBarcodeMode) {
        // Simulate automatic barcode detection after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _isBarcodeMode) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BarcodeResultsScreen(barcode: '0123456789'),
              ),
            );
          }
        });
      }
    });
  }

  void _toggleFlash() {
    setState(() {
      _isFlashOn = !_isFlashOn;
      _controller?.setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
    });
  }

  Future<void> _capturePhoto() async {
    if (!_isInitialized || _controller!.value.isTakingPicture) return;

    try {
      final XFile image = await _controller!.takePicture();
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodRecognitionResultsScreen(imagePath: image.path),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error taking picture: $e');
    }
  }

  void _onVoicePressed() {
    ref.read(voiceProvider.notifier).startRecording();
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
          // Process voice log - send to chat logic
          ref.read(chatStateProvider.notifier).sendMessage('global', 'I ate: $editedText');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Processing your food log...')),
          );
          ref.read(voiceProvider.notifier).reset();
        },
        onCancel: () {
          Navigator.pop(context);
          ref.read(voiceProvider.notifier).reset();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen for transcription complete
    ref.listen<VoiceState>(voiceProvider, (previous, next) {
      if (next.transcription != null && next.transcription!.isNotEmpty && previous?.transcription == null) {
        _showTranscriptionEditor(next.transcription!);
      }
    });
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera Viewfinder
          Center(
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: CameraPreview(_controller!),
            ),
          ),
          
          // AI Recognition Overlay (Mock)
          if (!_isBarcodeMode)
            _buildRecognitionOverlay(),

          // Barcode Viewfinder Overlay
          if (_isBarcodeMode)
            _buildBarcodeOverlay(),

          // Top Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top, bottom: 16),
              color: Colors.black.withOpacity(0.5),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Food Camera',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white),
                    onPressed: _toggleFlash,
                  ),
                ],
              ),
            ),
          ),

          // Voice Alternative Floating Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 70,
            right: 16,
            child: _VoiceAlternativeButton(onPressed: _onVoicePressed),
          ),

          // Bottom Controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              color: Colors.black.withOpacity(0.5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Gallery Button
                  IconButton(
                    icon: const Icon(Icons.photo_library, color: Colors.white, size: 32),
                    onPressed: () {
                      // Mock gallery access
                    },
                  ),
                  
                  // Capture Button
                  GestureDetector(
                    onTap: _isBarcodeMode ? null : _capturePhoto,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Barcode Mode Toggle
                  IconButton(
                    icon: Icon(
                      _isBarcodeMode ? Icons.camera_alt : Icons.barcode_reader,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: _toggleMode,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecognitionOverlay() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blue.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.blue)),
                ),
                const SizedBox(width: 12),
                Text(
                  'Identifying Food...',
                  style: TextStyle(color: Colors.blue.shade100, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Mock bounding boxes
          _MockBoundingBox(top: 100, left: 50, width: 100, height: 100, label: 'Chicken Breast'),
          _MockBoundingBox(top: 250, left: 180, width: 120, height: 80, label: 'Broccoli'),
        ],
      ),
    );
  }

  Widget _buildBarcodeOverlay() {
    return Center(
      child: Container(
        width: 250,
        height: 150,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            Center(
              child: Container(
                width: double.infinity,
                height: 2,
                color: Colors.red.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceAlternativeButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _VoiceAlternativeButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.mic, size: 18),
      label: const Text('Use Voice Instead'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.2),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

class _MockBoundingBox extends StatelessWidget {
  final double top;
  final double left;
  final double width;
  final double height;
  final String label;

  const _MockBoundingBox({
    required this.top,
    required this.left,
    required this.width,
    required this.height,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue, width: 2),
              borderRadius: BorderRadius.circular(4),
              color: Colors.blue.withOpacity(0.1),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: const BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4)),
            ),
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
