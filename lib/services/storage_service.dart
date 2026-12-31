import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class StorageService {
  static final Box tasksBox = Hive.box('tasks');

  static List<Task> getTasks() {
    return tasksBox.values
        .map((item) => Task.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<void> saveTask(Task task) async {
    await tasksBox.put(task.id, task.toMap());
  }

  static Future<void> deleteTask(String id) async {
    await tasksBox.delete(id);
  }
}
