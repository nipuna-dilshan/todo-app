import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_app/models/task.dart';

class TaskService {
  static const _writeTimeout = Duration(seconds: 10);

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  FirebaseAuth get _firebaseAuth => FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _taskCollection {
    final userId = _firebaseAuth.currentUser?.uid;
    if (userId == null) {
      throw const TaskServiceException('Sign in to access your tasks.');
    }

    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  Stream<List<Task>> watchTasks() {
    return _taskCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(_taskFromDocument).toList(growable: false),
        );
  }

  String createTaskId() => _taskCollection.doc().id;

  Future<void> addTask({
    required String id,
    required String title,
    required String description,
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
    String category = '',
  }) {
    final taskTitle = _validatedTitle(title);
    return _performWrite(
      () => _taskCollection.doc(id).set({
        'title': taskTitle,
        'description': description.trim(),
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
        'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate),
        'priority': priority.name,
        'category': category.trim(),
      }),
    );
  }

  Future<void> updateTask({
    required String id,
    required String title,
    required String description,
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
    String category = '',
  }) {
    final taskTitle = _validatedTitle(title);
    return _performWrite(
      () => _taskCollection.doc(id).update({
        'title': taskTitle,
        'description': description.trim(),
        'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate),
        'priority': priority.name,
        'category': category.trim(),
      }),
    );
  }

  Future<void> setCompleted({required String id, required bool isCompleted}) {
    return _performWrite(
      () => _taskCollection.doc(id).update({'isCompleted': isCompleted}),
    );
  }

  Future<void> deleteTask(String id) {
    return _performWrite(() => _taskCollection.doc(id).delete());
  }

  Task _taskFromDocument(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    final title = data['title'];
    final description = data['description'];
    final isCompleted = data['isCompleted'];
    final createdAt = data['createdAt'];
    final dueDate = data['dueDate'];
    final priority = data['priority'];
    final category = data['category'];

    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('A task is missing a valid title.');
    }
    if (description != null && description is! String) {
      throw const FormatException('A task description has an invalid type.');
    }
    if (isCompleted != null && isCompleted is! bool) {
      throw const FormatException('A task completion state is invalid.');
    }
    if (createdAt != null && createdAt is! Timestamp) {
      throw const FormatException('A task creation date is invalid.');
    }
    if (dueDate != null && dueDate is! Timestamp) {
      throw const FormatException('A task due date is invalid.');
    }
    if (priority != null && priority is! String) {
      throw const FormatException('A task priority has an invalid type.');
    }
    if (category != null && category is! String) {
      throw const FormatException('A task category has an invalid type.');
    }
    final taskPriority = switch (priority) {
      null || 'medium' => TaskPriority.medium,
      'low' => TaskPriority.low,
      'high' => TaskPriority.high,
      _ => throw const FormatException('A task priority is invalid.'),
    };

    return Task(
      id: document.id,
      title: title,
      description: description as String? ?? '',
      isCompleted: isCompleted as bool? ?? false,
      createdAt: (createdAt as Timestamp?)?.toDate(),
      dueDate: (dueDate as Timestamp?)?.toDate(),
      priority: taskPriority,
      category: category as String? ?? '',
    );
  }

  String _validatedTitle(String title) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw const TaskServiceException('Task title is required.');
    }
    return trimmedTitle;
  }

  Future<void> _performWrite(Future<void> Function() write) async {
    try {
      await write().timeout(_writeTimeout);
    } on TimeoutException {
      throw const TaskServiceException(
        'The connection is taking too long. Your task may sync when you are '
        'back online.',
      );
    } on FirebaseException catch (error) {
      throw TaskServiceException(_friendlyMessage(error.code));
    }
  }

  String _friendlyMessage(String code) {
    return switch (code) {
      'permission-denied' =>
        'Could not access tasks. Check the Firestore security rules.',
      'unauthenticated' => 'Please sign in again to access your tasks.',
      'not-found' => 'This task no longer exists. Refresh and try again.',
      'unavailable' || 'deadline-exceeded' =>
        'Could not reach Firestore. Check your connection and try again.',
      _ => 'We could not save that task. Please try again.',
    };
  }
}

class TaskServiceException implements Exception {
  const TaskServiceException(this.message);

  final String message;
}
