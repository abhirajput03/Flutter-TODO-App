import 'package:hive/hive.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 1)
class TodoModel {
  @HiveField(0)
  int id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  bool completed;

  @HiveField(4)
  String userId;

  @HiveField(5)
  String? firebaseId; 

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  DateTime updatedAt;

  TodoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.userId,
    this.completed = false,
    this.firebaseId,
    required this.createdAt,
    required this.updatedAt,
  });

  TodoModel copyWith({
    String? title,
    String? description,
    bool? completed,
    String? firebaseId,
    DateTime? updatedAt,
  }) {
    return TodoModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      userId: userId,
      firebaseId: firebaseId ?? this.firebaseId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "description": description,
      "completed": completed,
      "userId": userId,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  factory TodoModel.fromMap(Map<String, dynamic> map) {
    return TodoModel(
      id: map["id"],
      title: map["title"],
      description: map["description"],
      completed: map["completed"],
      userId: map["userId"],
      firebaseId: map["firebaseId"],
      createdAt: DateTime.parse(map["createdAt"]),
      updatedAt: DateTime.parse(map["updatedAt"]),
    );
  }
}