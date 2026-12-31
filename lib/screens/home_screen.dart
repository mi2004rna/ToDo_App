import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/task_item.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  void loadTasks() {
    setState(() {
      tasks = StorageService.getTasks();
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    });
  }

  Future<void> openAddTask() async {
    final task = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );

    if (task == null) return;

    await StorageService.saveTask(task);
    await NotificationService.scheduleTask(
      id: task.id.hashCode,
      title: task.title,
      date: task.dueDate,
    );
    loadTasks();
  }

  Future<void> toggleTask(Task task) async {
    final updated = task.copyWith(isDone: !task.isDone);
    await StorageService.saveTask(updated);
    if (updated.isDone) {
      await NotificationService.cancel(task.id.hashCode);
    }
    loadTasks();
  }

  Future<void> removeTask(Task task) async {
    await StorageService.deleteTask(task.id);
    await NotificationService.cancel(task.id.hashCode);
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task.isDone).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, d MMMM').format(DateTime.now()),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text('$completed of ${tasks.length} tasks completed'),
              const SizedBox(height: 16),
              Expanded(
                child: tasks.isEmpty
                    ? const Center(child: Text('No tasks yet. Add your first task!'))
                    : ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return TaskItem(
                            task: task,
                            onChanged: () => toggleTask(task),
                            onDelete: () => removeTask(task),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
