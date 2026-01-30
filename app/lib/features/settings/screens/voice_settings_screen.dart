import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/services/voice_service.dart';

class VoiceSettingsScreen extends ConsumerWidget {
  const VoiceSettingsScreen({super.key});

  final List<Map<String, String>> _languages = const [
    {'code': 'en-US', 'name': 'English (US)'},
    {'code': 'es-ES', 'name': 'Spanish'},
    {'code': 'fr-FR', 'name': 'French'},
    {'code': 'de-DE', 'name': 'German'},
    {'code': 'it-IT', 'name': 'Italian'},
    {'code': 'ja-JP', 'name': 'Japanese'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final prefs = ref.watch(voicePreferencesProvider);
    final notifier = ref.read(voicePreferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Settings'),
      ),
      body: ListView(
        children: [
          _buildSectionHeader(context, 'Voice Input'),
          SwitchListTile(
            title: const Text('Enable Voice Input'),
            subtitle: const Text('Allow the app to use your microphone for transcription'),
            value: prefs.voiceInputEnabled,
            onChanged: (value) => notifier.setVoiceInputEnabled(value),
          ),
          ListTile(
            title: const Text('Input Language'),
            subtitle: Text(_languages.firstWhere((l) => l['code'] == prefs.selectedLanguage)['name']!),
            trailing: const Icon(Icons.chevron_right),
            enabled: prefs.voiceInputEnabled,
            onTap: () => _showLanguagePicker(context, ref),
          ),
          
          const Divider(),
          _buildSectionHeader(context, 'Voice Output (Text-to-Speech)'),
          SwitchListTile(
            title: const Text('Enable Voice Responses'),
            subtitle: const Text('Have GoalMate speak its responses to you'),
            value: prefs.ttsEnabled,
            onChanged: (value) => notifier.setTtsEnabled(value),
          ),
          if (prefs.ttsEnabled) ...[
            ListTile(
              title: const Text('Speech Speed'),
              subtitle: Slider(
                value: prefs.speechSpeed,
                min: 0.5,
                max: 2.0,
                divisions: 6,
                label: '${prefs.speechSpeed}x',
                onChanged: (value) => notifier.setSpeechSpeed(value),
              ),
            ),
          ],

          const Divider(),
          _buildSectionHeader(context, 'Help & Feedback'),
          ListTile(
            title: const Text('Voice Integration Guide'),
            leading: const Icon(Icons.help_outline),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Privacy Information'),
            leading: const Icon(Icons.privacy_tip_outlined),
            onTap: () {},
          ),
          
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Transcriptions are processed using OpenAI Whisper for high accuracy. '
              'Audio recordings are temporary and deleted immediately after processing.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(voicePreferencesProvider.notifier);
    final selectedLanguage = ref.read(voicePreferencesProvider).selectedLanguage;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Select Language',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _languages.length,
                  itemBuilder: (context, index) {
                    final lang = _languages[index];
                    return ListTile(
                      title: Text(lang['name']!),
                      trailing: selectedLanguage == lang['code']
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                      onTap: () {
                        notifier.setSelectedLanguage(lang['code']!);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
