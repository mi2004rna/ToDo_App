class Task {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool isDone;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isDone = false,
  });

  Task copyWith({bool? isDone}) {
    return Task(
      id: id,
      title: title,
      description: description,
      dueDate: dueDate,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'isDone': isDone,
    };
  }

  factory Task.fromMap(Map data) {
    return Task(
      id: data['id'] as String,
      title: data['title'] as String,
      description: (data['description'] ?? '') as String,
      dueDate: DateTime.parse(data['dueDate'] as String),
      isDone: (data['isDone'] ?? false) as bool,
    );
  }
}
