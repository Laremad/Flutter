class TaskModel {
  int? id;
  String task;
  bool done;
  String createdAt;

  TaskModel({
    this.id,
    required this.task,
    required this.done,
    required this.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      task: json['Task'],
      done: json['done'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'Task': task,
      'done': done,
      'created_at': createdAt,
    };
  }
}
