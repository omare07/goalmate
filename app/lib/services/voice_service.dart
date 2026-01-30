import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:goalmate_app/config/api_config.dart';
import 'package:goalmate_app/config/app_config.dart';
import 'dart:async';

/// Voice recording states
enum VoiceRecordingState {
  idle,
  recording,
  processing,
  error,
}

/// Voice service for handling audio recording and transcription
class VoiceService {
  final AudioRecorder _recorder = AudioRecorder();
  String? _currentRecordingPath;

  /// Check if microphone permission is granted
  Future<bool> hasPermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  /// Request microphone permission
  Future<bool> requestPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Start recording audio
  Future<String?> startRecording() async {
    try {
      if (!await hasPermission()) {
        final granted = await requestPermission();
        if (!granted) throw Exception('Microphone permission denied');
      }
      if (!await _recorder.hasPermission()) {
        throw Exception('Recording not supported on this device');
      }
      await HapticFeedback.heavyImpact();
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentRecordingPath = '${tempDir.path}/voice_$timestamp.m4a';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
        path: _currentRecordingPath!,
      );
      return _currentRecordingPath;
    } catch (e) {
      print('Error starting recording: $e');
      return null;
    }
  }

  /// Stop recording and return the file path
  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      await HapticFeedback.mediumImpact();
      return path;
    } catch (e) {
      print('Error stopping recording: $e');
      return null;
    }
  }

  /// Cancel recording and delete the file
  Future<void> cancelRecording() async {
    try {
      await _recorder.stop();
      if (_currentRecordingPath != null) {
        final file = File(_currentRecordingPath!);
        if (await file.exists()) await file.delete();
      }
      _currentRecordingPath = null;
    } catch (e) {
      print('Error canceling recording: $e');
    }
  }

  /// Check if currently recording
  Future<bool> isRecording() async => await _recorder.isRecording();

  /// Get current recording amplitude
  Stream<double> getAmplitude() {
    return _recorder.onAmplitudeChanged(const Duration(milliseconds: 100))
        .map((amplitude) => amplitude.current);
  }

  /// Transcribe audio file using backend API or Mock
  Future<String> transcribeAudio(String audioPath, {String? language}) async {
    if (AppConfig.isDevelopmentMode || AppConfig.forceMockData) {
      await Future.delayed(const Duration(seconds: 1));
      return _generateMockTranscription();
    }
    try {
      final file = File(audioPath);
      if (!await file.exists()) throw Exception('Audio file not found');
      final uri = Uri.parse('${ApiConfig.baseUrl}/voice/transcribe');
      final request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath('audio', audioPath));
      if (language != null) request.fields['language'] = language;
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['transcription'] as String;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Transcription failed');
      }
    } catch (e) {
      print('Error transcribing audio: $e');
      throw Exception('Failed to transcribe audio: $e');
    } finally {
      _cleanUp(audioPath);
    }
  }

  String _generateMockTranscription() {
    final List<String> mocks = [
      "I need to buy milk and eggs on my way home tonight.",
      "Add a reminder to call my mom at 6 PM tomorrow.",
      "Log breakfast: two boiled eggs, one slice of whole grain toast, and a black coffee.",
      "Note: Meeting notes for project Alpha. We discussed the new UI designs and everyone seems happy with the camera integration.",
      "What's my calorie goal for today?",
    ];
    return mocks[DateTime.now().second % mocks.length];
  }

  void _cleanUp(String path) {
    try {
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
    } catch (e) {
      print('Error cleaning up: $e');
    }
  }

  void dispose() => _recorder.dispose();
}

/// Voice preferences model
class VoicePreferences {
  final bool voiceInputEnabled;
  final String selectedLanguage;
  final double speechSpeed;
  final bool ttsEnabled;

  const VoicePreferences({
    this.voiceInputEnabled = true,
    this.selectedLanguage = 'en-US',
    this.speechSpeed = 1.0,
    this.ttsEnabled = false,
  });

  VoicePreferences copyWith({
    bool? voiceInputEnabled,
    String? selectedLanguage,
    double? speechSpeed,
    bool? ttsEnabled,
  }) {
    return VoicePreferences(
      voiceInputEnabled: voiceInputEnabled ?? this.voiceInputEnabled,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      speechSpeed: speechSpeed ?? this.speechSpeed,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
    );
  }
}

class VoicePreferencesNotifier extends StateNotifier<VoicePreferences> {
  VoicePreferencesNotifier() : super(const VoicePreferences());
  void setVoiceInputEnabled(bool enabled) => state = state.copyWith(voiceInputEnabled: enabled);
  void setSelectedLanguage(String language) => state = state.copyWith(selectedLanguage: language);
  void setSpeechSpeed(double speed) => state = state.copyWith(speechSpeed: speed);
  void setTtsEnabled(bool enabled) => state = state.copyWith(ttsEnabled: enabled);
}

final voicePreferencesProvider = StateNotifierProvider<VoicePreferencesNotifier, VoicePreferences>((ref) => VoicePreferencesNotifier());

/// Voice state model
class VoiceState {
  final VoiceRecordingState state;
  final String? transcription;
  final String? error;
  final Duration recordingDuration;
  final double amplitude;

  const VoiceState({
    this.state = VoiceRecordingState.idle,
    this.transcription,
    this.error,
    this.recordingDuration = Duration.zero,
    this.amplitude = 0.0,
  });

  VoiceState copyWith({
    VoiceRecordingState? state,
    String? transcription,
    String? error,
    Duration? recordingDuration,
    double? amplitude,
  }) {
    return VoiceState(
      state: state ?? this.state,
      transcription: transcription ?? this.transcription,
      error: error ?? this.error,
      recordingDuration: recordingDuration ?? this.recordingDuration,
      amplitude: amplitude ?? this.amplitude,
    );
  }
}

/// Provider for voice service
final voiceServiceProvider = Provider<VoiceService>((ref) {
  final service = VoiceService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Voice provider for managing voice recording state
class VoiceNotifier extends StateNotifier<VoiceState> {
  final VoiceService _voiceService;
  final Ref _ref;
  StreamSubscription<double>? _amplitudeSubscription;
  Timer? _durationTimer;

  VoiceNotifier(this._voiceService, this._ref) : super(const VoiceState());

  Future<void> startRecording() async {
    try {
      final prefs = _ref.read(voicePreferencesProvider);
      if (!prefs.voiceInputEnabled) return;

      final path = await _voiceService.startRecording();
      if (path != null) {
        state = state.copyWith(
          state: VoiceRecordingState.recording,
          error: null,
          transcription: null,
          recordingDuration: Duration.zero,
          amplitude: 0.0,
        );
        _amplitudeSubscription?.cancel();
        _amplitudeSubscription = _voiceService.getAmplitude().listen((amp) => state = state.copyWith(amplitude: amp));
        _durationTimer?.cancel();
        _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) => state = state.copyWith(recordingDuration: Duration(seconds: timer.tick)));
      } else {
        state = state.copyWith(state: VoiceRecordingState.error, error: 'Failed to start recording');
      }
    } catch (e) {
      state = state.copyWith(state: VoiceRecordingState.error, error: e.toString());
    }
  }

  Future<void> stopRecordingAndTranscribe() async {
    try {
      _cleanupRecording();
      state = state.copyWith(state: VoiceRecordingState.processing);
      final audioPath = await _voiceService.stopRecording();
      if (audioPath == null) throw Exception('Failed to stop recording');
      
      final prefs = _ref.read(voicePreferencesProvider);
      final transcription = await _voiceService.transcribeAudio(audioPath, language: prefs.selectedLanguage);
      state = state.copyWith(state: VoiceRecordingState.idle, transcription: transcription, error: null);
    } catch (e) {
      state = state.copyWith(state: VoiceRecordingState.error, error: e.toString());
    }
  }

  Future<void> cancelRecording() async {
    _cleanupRecording();
    await _voiceService.cancelRecording();
    state = const VoiceState();
  }

  void reset() {
    _cleanupRecording();
    state = const VoiceState();
  }

  void _cleanupRecording() {
    _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;
    _durationTimer?.cancel();
    _durationTimer = null;
  }

  @override
  void dispose() {
    _cleanupRecording();
    super.dispose();
  }
}

/// Provider for voice state
final voiceProvider = StateNotifierProvider<VoiceNotifier, VoiceState>((ref) {
  final service = ref.watch(voiceServiceProvider);
  return VoiceNotifier(service, ref);
});
