/// Project model
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.path,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.favorite = false,
  });

  final String id;
  final String name;
  final String path;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final bool favorite;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'path': path,
    'description': description,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'tags': tags,
    'favorite': favorite,
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as String,
    name: json['name'] as String,
    path: json['path'] as String,
    description: json['description'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    tags: List<String>.from(json['tags'] as List? ?? []),
    favorite: json['favorite'] as bool? ?? false,
  );

  Project copyWith({
    String? id,
    String? name,
    String? path,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? favorite,
  }) => Project(
    id: id ?? this.id,
    name: name ?? this.name,
    path: path ?? this.path,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    tags: tags ?? this.tags,
    favorite: favorite ?? this.favorite,
  );
}

/// Project task model
class ProjectTask {
  const ProjectTask({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    this.tags = const [],
  });

  final String id;
  final String projectId;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final List<String> tags;

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'title': title,
    'description': description,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'priority': priority.name,
    'status': status.name,
    'tags': tags,
  };

  factory ProjectTask.fromJson(Map<String, dynamic> json) => ProjectTask(
    id: json['id'] as String,
    projectId: json['projectId'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    dueDate: json['dueDate'] != null
        ? DateTime.parse(json['dueDate'] as String)
        : null,
    priority: TaskPriority.values.firstWhere(
      (p) => p.name == json['priority'],
      orElse: () => TaskPriority.medium,
    ),
    status: TaskStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => TaskStatus.todo,
    ),
    tags: List<String>.from(json['tags'] as List? ?? []),
  );

  ProjectTask copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    List<String>? tags,
  }) => ProjectTask(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    title: title ?? this.title,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    dueDate: dueDate ?? this.dueDate,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    tags: tags ?? this.tags,
  );
}

/// Task priority enum
enum TaskPriority {
  low('Low', 0),
  medium('Medium', 1),
  high('High', 2),
  critical('Critical', 3);

  const TaskPriority(this.label, this.value);
  final String label;
  final int value;
}

/// Task status enum
enum TaskStatus {
  todo('To Do'),
  inProgress('In Progress'),
  review('Review'),
  done('Done');

  const TaskStatus(this.label);
  final String label;
}
