// Notes List Screen - Riverpod Version
// Main screen for displaying and managing notes

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/features/notes/providers/note_provider.dart';
import 'package:goalmate_app/features/notes/models/note_model.dart';
import 'package:goalmate_app/features/notes/screens/note_editor_screen.dart';
import 'package:goalmate_app/features/chat/providers/conversation_provider.dart';
import 'package:goalmate_app/widgets/voice_button.dart';
import 'package:goalmate_app/widgets/voice_recording_overlay.dart';
import 'package:goalmate_app/widgets/voice_transcription_editor.dart';
import 'package:goalmate_app/services/voice_service.dart';

class NotesListScreen extends ConsumerStatefulWidget {
  const NotesListScreen({super.key});

  @override
  ConsumerState<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends ConsumerState<NotesListScreen> {
  bool _showArchived = false;

  @override
  void initState() {
    super.initState();
    // Load data after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final notifier = ref.read(noteProvider.notifier);
    await Future.wait([
      notifier.loadNotes(),
      notifier.loadUserTags(),
      notifier.loadUserCategories(),
      notifier.loadStats(),
    ]);
  }

  void _navigateToEditor({NoteModel? note}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(note: note),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noteState = ref.watch(noteProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            icon: Icon(_showArchived ? Icons.unarchive : Icons.archive),
            onPressed: () {
              setState(() {
                _showArchived = !_showArchived;
              });
              ref.read(noteProvider.notifier).loadNotes(showArchived: _showArchived);
            },
            tooltip: _showArchived ? 'Show Active' : 'Show Archived',
          ),
        ],
      ),
      body: noteState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : noteState.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${noteState.error}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.read(noteProvider.notifier).loadNotes(
                              showArchived: _showArchived,
                            ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _buildNotesList(noteState, theme),
      floatingActionButton: !_showArchived
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                VoiceButton(
                  onTranscriptionComplete: () {
                    final voiceState = ref.read(voiceProvider);
                    if (voiceState.transcription != null) {
                      _handleVoiceTranscription(voiceState.transcription!);
                    }
                  },
                ),
                const SizedBox(height: 16),
                FloatingActionButton(
                  onPressed: () => _navigateToEditor(),
                  child: const Icon(Icons.add),
                ),
              ],
            )
          : null,
    );
  }

  void _handleVoiceTranscription(String text) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceTranscriptionEditor(
        initialText: text,
        onConfirm: (editedText) {
          Navigator.pop(context);
          // For now, send to the global chat state as a note creation request
          ref.read(chatStateProvider.notifier).sendMessage(
            'global',
            'Take a note: $editedText',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saving your note...')),
          );
        },
        onCancel: () {
          Navigator.pop(context);
          ref.read(voiceProvider.notifier).reset();
        },
      ),
    );
  }

  Widget _buildNotesList(NoteState noteState, ThemeData theme) {
    final notes = _showArchived ? noteState.archivedNotes : noteState.notes;

    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _showArchived ? Icons.archive_outlined : Icons.note_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _showArchived ? 'No archived notes' : 'No notes yet',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (!_showArchived) const Text('Tap + to create your first note'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(noteProvider.notifier).loadNotes(
            showArchived: _showArchived,
          ),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                note.isPinned ? Icons.push_pin : Icons.note,
                color: note.isPinned ? theme.colorScheme.primary : null,
              ),
              title: Text(
                note.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (note.tags.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      children: note.tags.take(3).map((tag) {
                        return Chip(
                          label: Text(tag, style: const TextStyle(fontSize: 10)),
                          visualDensity: VisualDensity.compact,
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
              trailing: note.category != null
                  ? Chip(
                      label: Text(note.category!, style: const TextStyle(fontSize: 10)),
                      visualDensity: VisualDensity.compact,
                    )
                  : null,
              onTap: () => _navigateToEditor(note: note),
            ),
          );
        },
      ),
    );
  }
}
