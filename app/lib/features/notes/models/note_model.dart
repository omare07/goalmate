// Note Model
// Data model for notes matching backend schema

class NoteModel {
  final String id;
  final String userId;
  final String title;
  final String content;
  final List<String> tags;
  final String? category;
  final bool isPinned;
  final bool isArchived;
  final String? aiSummary;
  final Map<String, dynamic>? aiEntities;
  final String? audioUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<LinkedTask>? linkedTasks;

  NoteModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.tags,
    this.category,
    required this.isPinned,
    required this.isArchived,
    this.aiSummary,
    this.aiEntities,
    this.audioUrl,
    required this.createdAt,
    required this.updatedAt,
    this.linkedTasks,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      tags: List<String>.from(json['tags'] as List),
      category: json['category'] as String?,
      isPinned: json['isPinned'] as bool,
      isArchived: json['isArchived'] as bool,
      aiSummary: json['aiSummary'] as String?,
      aiEntities: json['aiEntities'] as Map<String, dynamic>?,
      audioUrl: json['audioUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      linkedTasks: json['linkedTasks'] != null
          ? (json['linkedTasks'] as List)
              .map((task) => LinkedTask.fromJson(task as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'content': content,
      'tags': tags,
      'category': category,
      'isPinned': isPinned,
      'isArchived': isArchived,
      'aiSummary': aiSummary,
      'aiEntities': aiEntities,
      'audioUrl': audioUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (linkedTasks != null)
        'linkedTasks': linkedTasks!.map((task) => task.toJson()).toList(),
    };
  }

  NoteModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? content,
    List<String>? tags,
    String? category,
    bool? isPinned,
    bool? isArchived,
    String? aiSummary,
    Map<String, dynamic>? aiEntities,
    String? audioUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<LinkedTask>? linkedTasks,
  }) {
    return NoteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      category: category ?? this.category,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      aiSummary: aiSummary ?? this.aiSummary,
      aiEntities: aiEntities ?? this.aiEntities,
      audioUrl: audioUrl ?? this.audioUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      linkedTasks: linkedTasks ?? this.linkedTasks,
    );
  }

  // Get word count
  int get wordCount {
    return content.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;
  }

  // Get content preview (first 150 characters)
  String get preview {
    if (content.length <= 150) return content;
    return '${content.substring(0, 150)}...';
  }

  // Get people mentioned from AI entities
  List<String> get people {
    if (aiEntities == null) return [];
    final peopleList = aiEntities!['people'];
    if (peopleList is List) {
      return List<String>.from(peopleList);
    }
    return [];
  }

  // Get places mentioned from AI entities
  List<String> get places {
    if (aiEntities == null) return [];
    final placesList = aiEntities!['places'];
    if (placesList is List) {
      return List<String>.from(placesList);
    }
    return [];
  }

  // Get topics from AI entities
  List<String> get topics {
    if (aiEntities == null) return [];
    final topicsList = aiEntities!['topics'];
    if (topicsList is List) {
      return List<String>.from(topicsList);
    }
    return [];
  }
}

class LinkedTask {
  final String id;
  final String title;
  final String? description;
  final String status;
  final String? priority;
  final DateTime? dueDate;
  final String? dueTime;

  LinkedTask({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.priority,
    this.dueDate,
    this.dueTime,
  });

  factory LinkedTask.fromJson(Map<String, dynamic> json) {
    return LinkedTask(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      status: json['status'] as String,
      priority: json['priority'] as String?,
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      dueTime: json['dueTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'dueDate': dueDate?.toIso8601String(),
      'dueTime': dueTime,
    };
  }
}

// Create Note Input
class CreateNoteInput {
  final String title;
  final String content;
  final List<String>? tags;
  final String? category;
  final bool? isPinned;

  CreateNoteInput({
    required this.title,
    required this.content,
    this.tags,
    this.category,
    this.isPinned,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      if (tags != null) 'tags': tags,
      if (category != null) 'category': category,
      if (isPinned != null) 'isPinned': isPinned,
    };
  }
}

// Update Note Input
class UpdateNoteInput {
  final String? title;
  final String? content;
  final List<String>? tags;
  final String? category;
  final bool? isPinned;
  final bool? isArchived;

  UpdateNoteInput({
    this.title,
    this.content,
    this.tags,
    this.category,
    this.isPinned,
    this.isArchived,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (title != null) data['title'] = title;
    if (content != null) data['content'] = content;
    if (tags != null) data['tags'] = tags;
    if (category != null) data['category'] = category;
    if (isPinned != null) data['isPinned'] = isPinned;
    if (isArchived != null) data['isArchived'] = isArchived;
    return data;
  }
}

// Note Filters
class NoteFilters {
  final String? search;
  final List<String>? tags;
  final String? category;
  final bool? isPinned;
  final bool? isArchived;
  final DateTime? startDate;
  final DateTime? endDate;
  final String sortBy;
  final String sortOrder;

  NoteFilters({
    this.search,
    this.tags,
    this.category,
    this.isPinned,
    this.isArchived,
    this.startDate,
    this.endDate,
    this.sortBy = 'createdAt',
    this.sortOrder = 'desc',
  });

  Map<String, String> toQueryParams() {
    final Map<String, String> params = {};
    if (search != null && search!.isNotEmpty) params['search'] = search!;
    if (tags != null && tags!.isNotEmpty) params['tags'] = tags!.join(',');
    if (category != null) params['category'] = category!;
    if (isPinned != null) params['isPinned'] = isPinned.toString();
    if (isArchived != null) params['isArchived'] = isArchived.toString();
    if (startDate != null) params['startDate'] = startDate!.toIso8601String();
    if (endDate != null) params['endDate'] = endDate!.toIso8601String();
    params['sortBy'] = sortBy;
    params['sortOrder'] = sortOrder;
    return params;
  }

  NoteFilters copyWith({
    String? search,
    List<String>? tags,
    String? category,
    bool? isPinned,
    bool? isArchived,
    DateTime? startDate,
    DateTime? endDate,
    String? sortBy,
    String? sortOrder,
  }) {
    return NoteFilters(
      search: search ?? this.search,
      tags: tags ?? this.tags,
      category: category ?? this.category,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
