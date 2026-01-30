import '../features/notes/models/note_model.dart';
import '../features/tasks/models/task_model.dart';
import 'models/conversation.dart';
import 'models/message.dart';

/// Mock data for Notes and Tasks features
class MockAppData {
  /// Mock notes
  static List<NoteModel> getMockNotes() {
    return [
      NoteModel(
        id: 'note-1',
        userId: 'mock-user',
        title: 'Meeting Notes',
        content: 'Discussed project timeline and deliverables. Key points:\n- Phase 6 diet tracker in progress\n- Backend API endpoints ready\n- Mobile UI looking great',
        tags: const ['work', 'meeting'],
        isPinned: true,
        isArchived: false,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      NoteModel(
        id: 'note-2',
        userId: 'mock-user',
        title: 'Shopping List',
        content: 'Groceries to buy:\n- Chicken breast\n- Brown rice\n- Avocados\n- Greek yogurt\n- Bananas\n- Vegetables',
        tags: const ['personal', 'shopping'],
        isPinned: false,
        isArchived: false,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      NoteModel(
        id: 'note-3',
        userId: 'mock-user',
        title: 'Workout Plan',
        content: 'Monday: Upper body\nTuesday: Cardio\nWednesday: Lower body\nThursday: Rest\nFriday: Full body\nWeekend: Active recovery',
        tags: const ['fitness', 'health'],
        isPinned: false,
        isArchived: false,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NoteModel(
        id: 'note-4',
        userId: 'mock-user',
        title: 'App Ideas',
        content: 'Features to add:\n- Voice input for food logging\n- Meal templates\n- Weekly analytics\n- Export to PDF',
        tags: const ['development', 'ideas'],
        isPinned: true,
        isArchived: false,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  /// Mock tasks
  static List<Task> getMockTasks() {
    return [
      Task(
        id: 'task-1',
        title: 'Complete Phase 6 implementation',
        description: 'Finish diet tracker UI and test all features',
        status: 'in_progress',
        priority: 'high',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        tags: const ['development', 'urgent'],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Task(
        id: 'task-2',
        title: 'Review backend API endpoints',
        description: 'Test all diet tracking endpoints with Postman',
        status: 'pending',
        priority: 'medium',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        tags: const ['backend', 'testing'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Task(
        id: 'task-3',
        title: 'Write documentation',
        description: 'Document diet tracker features and API usage',
        status: 'pending',
        priority: 'low',
        dueDate: DateTime.now().add(const Duration(days: 10)),
        tags: const ['documentation'],
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
      Task(
        id: 'task-4',
        title: 'Buy groceries',
        description: 'Get items from shopping list',
        status: 'completed',
        priority: 'medium',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        tags: const ['personal', 'shopping'],
        completedAt: DateTime.now().subtract(const Duration(hours: 8)),
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
      Task(
        id: 'task-5',
        title: 'Morning workout',
        description: 'Upper body strength training',
        status: 'completed',
        priority: 'high',
        dueDate: DateTime.now(),
        tags: const ['fitness', 'health'],
        completedAt: DateTime.now().subtract(const Duration(hours: 6)),
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
    ];
  }

  /// Mock conversations
  static List<Conversation> getMockConversations() {
    return [
      Conversation(
        id: 'conv-1',
        userId: 'mock-user',
        title: 'Initial Consultation',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        updatedAt: DateTime.now().subtract(const Duration(minutes: 30)),
        messages: getMockMessages('conv-1'),
      ),
      Conversation(
        id: 'conv-2',
        userId: 'mock-user',
        title: 'Diet Advice',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        messages: getMockMessages('conv-2'),
      ),
    ];
  }

  /// Mock messages for a conversation
  static List<Message> getMockMessages(String conversationId) {
    if (conversationId == 'conv-1') {
      return [
        Message(
          id: 'msg-1',
          conversationId: 'conv-1',
          role: 'assistant',
          content: 'Hello! I am GoalMate, your AI personal assistant. How can I help you today?',
          createdAt: DateTime.now().subtract(const Duration(days: 7, hours: 1)),
        ),
        Message(
          id: 'msg-2',
          conversationId: 'conv-1',
          role: 'user',
          content: 'I want to track my diet and tasks.',
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
        ),
        Message(
          id: 'msg-3',
          conversationId: 'conv-1',
          role: 'assistant',
          content: 'That sounds like a great plan! I can help you log your meals, track your nutritional intake, and manage your daily tasks. What would you like to start with?',
          createdAt: DateTime.now().subtract(const Duration(days: 7)).add(const Duration(seconds: 30)),
        ),
      ];
    } else if (conversationId == 'conv-2') {
      return [
        Message(
          id: 'msg-4',
          conversationId: 'conv-2',
          role: 'user',
          content: 'Is chicken breast good for protein?',
          createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
        ),
        Message(
          id: 'msg-5',
          conversationId: 'conv-2',
          role: 'assistant',
          content: 'Yes, chicken breast is an excellent source of lean protein! It is low in fat and high in essential nutrients. A typical 100g serving contains about 31g of protein.',
          intent: 'diet_advice',
          entities: {'food': 'chicken breast', 'nutrient': 'protein'},
          createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 2)),
        ),
      ];
    }
    return [];
  }

  /// Search notes by query
  static List<NoteModel> searchMockNotes(String query) {
    if (query.isEmpty) return getMockNotes();
    
    final lowerQuery = query.toLowerCase();
    return getMockNotes().where((note) {
      return note.title.toLowerCase().contains(lowerQuery) ||
             note.content.toLowerCase().contains(lowerQuery) ||
             note.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  /// Filter tasks by status
  static List<Task> filterMockTasks({String? status, String? priority}) {
    var tasks = getMockTasks();
    
    if (status != null) {
      tasks = tasks.where((task) => task.status == status).toList();
    }
    
    if (priority != null) {
      tasks = tasks.where((task) => task.priority == priority).toList();
    }
    
    return tasks;
  }
}
