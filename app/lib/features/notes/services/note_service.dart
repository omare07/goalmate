// Note Service
// API client for note operations

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note_model.dart';
import '../../../config/api_config.dart';
import '../../../services/api_client.dart';

class NoteService {
  final String baseUrl = ApiConfig.baseUrl;
  final ApiClient _apiClient;

  NoteService(this._apiClient);

  // Get authorization headers
  Future<Map<String, String>> _getHeaders() async {
    final token = await _apiClient.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Get all notes with filters
  Future<List<NoteModel>> getNotes({
    NoteFilters? filters,
    int limit = 50,
    int offset = 0,
  }) async {
    final headers = await _getHeaders();
    final queryParams = filters?.toQueryParams() ?? {};
    queryParams['limit'] = limit.toString();
    queryParams['offset'] = offset.toString();

    final uri = Uri.parse('$baseUrl/notes').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final notes = (data['data'] as List)
          .map((note) => NoteModel.fromJson(note as Map<String, dynamic>))
          .toList();
      return notes;
    } else {
      throw Exception('Failed to load notes: ${response.body}');
    }
  }

  // Get a single note by ID
  Future<NoteModel> getNote(String id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/notes/$id'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return NoteModel.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to load note: ${response.body}');
    }
  }

  // Create a new note
  Future<NoteModel> createNote(CreateNoteInput input) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/notes'),
      headers: headers,
      body: json.encode(input.toJson()),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return NoteModel.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to create note: ${response.body}');
    }
  }

  // Update a note
  Future<NoteModel> updateNote(String id, UpdateNoteInput input) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/notes/$id'),
      headers: headers,
      body: json.encode(input.toJson()),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return NoteModel.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to update note: ${response.body}');
    }
  }

  // Delete a note
  Future<void> deleteNote(String id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/notes/$id'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete note: ${response.body}');
    }
  }

  // Archive a note
  Future<NoteModel> archiveNote(String id) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/notes/$id/archive'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return NoteModel.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to archive note: ${response.body}');
    }
  }

  // Restore an archived note
  Future<NoteModel> restoreNote(String id) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/notes/$id/restore'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return NoteModel.fromJson(data['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to restore note: ${response.body}');
    }
  }

  // Get related notes
  Future<List<NoteModel>> getRelatedNotes(String id, {int limit = 5}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('$baseUrl/notes/$id/related')
        .replace(queryParameters: {'limit': limit.toString()});
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final notes = (data['data'] as List)
          .map((note) => NoteModel.fromJson(note as Map<String, dynamic>))
          .toList();
      return notes;
    } else {
      throw Exception('Failed to load related notes: ${response.body}');
    }
  }

  // Search notes
  Future<List<NoteModel>> searchNotes(String query, {int limit = 20}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('$baseUrl/notes/search').replace(queryParameters: {
      'q': query,
      'limit': limit.toString(),
    });
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final notes = (data['data'] as List)
          .map((note) => NoteModel.fromJson(note as Map<String, dynamic>))
          .toList();
      return notes;
    } else {
      throw Exception('Failed to search notes: ${response.body}');
    }
  }

  // Bulk delete notes
  Future<int> bulkDeleteNotes(List<String> ids) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/notes/bulk/delete'),
      headers: headers,
      body: json.encode({'ids': ids}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data']['count'] as int;
    } else {
      throw Exception('Failed to bulk delete notes: ${response.body}');
    }
  }

  // Bulk archive notes
  Future<int> bulkArchiveNotes(List<String> ids) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/notes/bulk/archive'),
      headers: headers,
      body: json.encode({'ids': ids}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data']['count'] as int;
    } else {
      throw Exception('Failed to bulk archive notes: ${response.body}');
    }
  }

  // Bulk tag notes
  Future<int> bulkTagNotes(List<String> ids, List<String> tags) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/notes/bulk/tag'),
      headers: headers,
      body: json.encode({'ids': ids, 'tags': tags}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data']['count'] as int;
    } else {
      throw Exception('Failed to bulk tag notes: ${response.body}');
    }
  }

  // Get all user tags
  Future<List<String>> getUserTags() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/notes/tags'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<String>.from(data['data'] as List);
    } else {
      throw Exception('Failed to load tags: ${response.body}');
    }
  }

  // Get all user categories
  Future<List<String>> getUserCategories() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/notes/categories'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<String>.from(data['data'] as List);
    } else {
      throw Exception('Failed to load categories: ${response.body}');
    }
  }

  // Get note statistics
  Future<Map<String, dynamic>> getNoteStats() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/notes/stats'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'] as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load note stats: ${response.body}');
    }
  }
}
