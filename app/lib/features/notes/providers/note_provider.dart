// Note Provider for Riverpod
// State management for notes using StateNotifier

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note_model.dart';
import '../services/note_service.dart';
import '../../../services/api_client.dart';
import '../../../providers/api_client_provider.dart';
import '../../../config/app_config.dart';
import '../../../data/mock_app_data.dart';

// Note state class
class NoteState {
  final List<NoteModel> notes;
  final List<NoteModel> archivedNotes;
  final List<String> userTags;
  final List<String> userCategories;
  final Map<String, dynamic>? stats;
  final NoteFilters currentFilters;
  final bool isLoading;
  final String? error;
  final bool isSelectionMode;
  final Set<String> selectedNoteIds;

  NoteState({
    this.notes = const [],
    this.archivedNotes = const [],
    this.userTags = const [],
    this.userCategories = const [],
    this.stats,
    NoteFilters? currentFilters,
    this.isLoading = false,
    this.error,
    this.isSelectionMode = false,
    Set<String>? selectedNoteIds,
  })  : currentFilters = currentFilters ?? NoteFilters(),
        selectedNoteIds = selectedNoteIds ?? {};

  NoteState copyWith({
    List<NoteModel>? notes,
    List<NoteModel>? archivedNotes,
    List<String>? userTags,
    List<String>? userCategories,
    Map<String, dynamic>? stats,
    NoteFilters? currentFilters,
    bool? isLoading,
    String? error,
    bool? isSelectionMode,
    Set<String>? selectedNoteIds,
  }) {
    return NoteState(
      notes: notes ?? this.notes,
      archivedNotes: archivedNotes ?? this.archivedNotes,
      userTags: userTags ?? this.userTags,
      userCategories: userCategories ?? this.userCategories,
      stats: stats ?? this.stats,
      currentFilters: currentFilters ?? this.currentFilters,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isSelectionMode: isSelectionMode ?? this.isSelectionMode,
      selectedNoteIds: selectedNoteIds ?? this.selectedNoteIds,
    );
  }

  List<NoteModel> get pinnedNotes =>
      notes.where((note) => note.isPinned).toList();

  Map<String, List<NoteModel>> get notesByCategory {
    final Map<String, List<NoteModel>> categorized = {};
    for (final note in notes) {
      final category = note.category ?? 'Uncategorized';
      categorized.putIfAbsent(category, () => []).add(note);
    }
    return categorized;
  }

  int get selectedCount => selectedNoteIds.length;
}

// Note StateNotifier
class NoteNotifier extends StateNotifier<NoteState> {
  final ApiClient _apiClient;
  late final NoteService _noteService;

  NoteNotifier(this._apiClient) : super(NoteState()) {
    _noteService = NoteService(_apiClient);
  }

  // Load notes with filters
  Future<void> loadNotes({NoteFilters? filters, bool showArchived = false}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // If forceMockData is enabled, return mock data immediately
      if (AppConfig.forceMockData) {
        if (AppConfig.enableLogging) {
          print('⚠️ Using mock notes data (forceMockData enabled)');
        }
        final mockNotes = MockAppData.getMockNotes();
        state = state.copyWith(
          notes: mockNotes,
          isLoading: false,
        );
        return;
      }

      final effectiveFilters = filters ?? state.currentFilters;
      final updatedFilters = effectiveFilters.copyWith(isArchived: showArchived);

      final loadedNotes = await _noteService.getNotes(filters: updatedFilters);

      if (showArchived) {
        state = state.copyWith(
          archivedNotes: loadedNotes,
          currentFilters: updatedFilters,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          notes: loadedNotes,
          currentFilters: updatedFilters,
          isLoading: false,
        );
      }
    } catch (e) {
      // If in development mode and backend fails, return mock data
      if (AppConfig.isDevelopmentMode) {
        if (AppConfig.enableLogging) {
          print('⚠️ Backend unavailable, using mock notes data');
        }
        final mockNotes = MockAppData.getMockNotes();
        state = state.copyWith(
          notes: mockNotes,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          error: e.toString(),
          isLoading: false,
        );
      }
    }
  }

  // Refresh notes
  Future<void> refreshNotes() async {
    await loadNotes(filters: state.currentFilters);
  }

  // Load user tags
  Future<void> loadUserTags() async {
    try {
      final tags = await _noteService.getUserTags();
      state = state.copyWith(userTags: tags);
    } catch (e) {
      // Silent fail for tags
    }
  }

  // Load user categories
  Future<void> loadUserCategories() async {
    try {
      final categories = await _noteService.getUserCategories();
      state = state.copyWith(userCategories: categories);
    } catch (e) {
      // Silent fail for categories
    }
  }

  // Load note statistics
  Future<void> loadStats() async {
    try {
      final stats = await _noteService.getNoteStats();
      state = state.copyWith(stats: stats);
    } catch (e) {
      // Silent fail for stats
    }
  }

  // Create a new note
  Future<NoteModel?> createNote(CreateNoteInput input) async {
    try {
      final note = await _noteService.createNote(input);
      state = state.copyWith(
        notes: [note, ...state.notes],
      );
      return note;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  // Update a note
  Future<bool> updateNote(String id, UpdateNoteInput input) async {
    try {
      final updatedNote = await _noteService.updateNote(id, input);
      final notes = state.notes.toList();
      final index = notes.indexWhere((note) => note.id == id);
      if (index != -1) {
        notes[index] = updatedNote;
        state = state.copyWith(notes: notes);
      }
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Delete a note
  Future<bool> deleteNote(String id) async {
    try {
      await _noteService.deleteNote(id);
      state = state.copyWith(
        notes: state.notes.where((note) => note.id != id).toList(),
        archivedNotes: state.archivedNotes.where((note) => note.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Archive a note
  Future<bool> archiveNote(String id) async {
    try {
      final archivedNote = await _noteService.archiveNote(id);
      state = state.copyWith(
        notes: state.notes.where((note) => note.id != id).toList(),
        archivedNotes: [...state.archivedNotes, archivedNote],
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Restore a note
  Future<bool> restoreNote(String id) async {
    try {
      final restoredNote = await _noteService.restoreNote(id);
      state = state.copyWith(
        archivedNotes: state.archivedNotes.where((note) => note.id != id).toList(),
        notes: [restoredNote, ...state.notes],
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Toggle pin status
  Future<bool> togglePin(String id) async {
    final note = state.notes.firstWhere((n) => n.id == id);
    return await updateNote(
      id,
      UpdateNoteInput(isPinned: !note.isPinned),
    );
  }

  // Search notes
  Future<List<NoteModel>> searchNotes(String query) async {
    try {
      return await _noteService.searchNotes(query);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return [];
    }
  }

  // Get related notes
  Future<List<NoteModel>> getRelatedNotes(String id) async {
    try {
      return await _noteService.getRelatedNotes(id);
    } catch (e) {
      return [];
    }
  }

  // Update filters
  void updateFilters(NoteFilters filters) {
    loadNotes(filters: filters);
  }

  // Clear filters
  void clearFilters() {
    loadNotes(filters: NoteFilters());
  }

  // Selection mode methods
  void enterSelectionMode() {
    state = state.copyWith(
      isSelectionMode: true,
      selectedNoteIds: {},
    );
  }

  void exitSelectionMode() {
    state = state.copyWith(
      isSelectionMode: false,
      selectedNoteIds: {},
    );
  }

  void toggleNoteSelection(String noteId) {
    final selected = Set<String>.from(state.selectedNoteIds);
    if (selected.contains(noteId)) {
      selected.remove(noteId);
    } else {
      selected.add(noteId);
    }
    state = state.copyWith(selectedNoteIds: selected);
  }

  void selectAllNotes() {
    final allIds = state.notes.map((note) => note.id).toSet();
    state = state.copyWith(selectedNoteIds: allIds);
  }

  void deselectAllNotes() {
    state = state.copyWith(selectedNoteIds: {});
  }

  bool isNoteSelected(String noteId) {
    return state.selectedNoteIds.contains(noteId);
  }

  // Bulk operations
  Future<bool> bulkDeleteSelected() async {
    if (state.selectedNoteIds.isEmpty) return false;

    try {
      final ids = state.selectedNoteIds.toList();
      await _noteService.bulkDeleteNotes(ids);
      state = state.copyWith(
        notes: state.notes.where((note) => !ids.contains(note.id)).toList(),
        isSelectionMode: false,
        selectedNoteIds: {},
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> bulkArchiveSelected() async {
    if (state.selectedNoteIds.isEmpty) return false;

    try {
      final ids = state.selectedNoteIds.toList();
      await _noteService.bulkArchiveNotes(ids);
      state = state.copyWith(
        notes: state.notes.where((note) => !ids.contains(note.id)).toList(),
        isSelectionMode: false,
        selectedNoteIds: {},
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> bulkTagSelected(List<String> tags) async {
    if (state.selectedNoteIds.isEmpty) return false;

    try {
      final ids = state.selectedNoteIds.toList();
      await _noteService.bulkTagNotes(ids, tags);

      // Update local notes with new tags
      final notes = state.notes.toList();
      for (final id in ids) {
        final index = notes.indexWhere((note) => note.id == id);
        if (index != -1) {
          final note = notes[index];
          final updatedTags = {...note.tags, ...tags}.toList();
          notes[index] = note.copyWith(tags: updatedTags);
        }
      }

      state = state.copyWith(
        notes: notes,
        isSelectionMode: false,
        selectedNoteIds: {},
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Provider
final noteProvider = StateNotifierProvider<NoteNotifier, NoteState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NoteNotifier(apiClient);
});
