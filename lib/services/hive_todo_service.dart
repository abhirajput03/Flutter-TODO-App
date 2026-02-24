import 'package:hive/hive.dart';
import '../models/todo_model.dart';

class HiveTodoService {
  static final Box<TodoModel> box = Hive.box<TodoModel>("todos");
  static bool unsynced = false;

  // Get all todos from Hive
  static List<TodoModel> getTodos() {
    return box.values.toList();
  }

  static Future addTodo(TodoModel todo) async {
    await box.add(todo);
    unsynced = true;
  }

  // Update existing todo locally by index
  static Future updateTodo(int index, TodoModel todo) async {
    final updatedTodo = todo.copyWith(updatedAt: DateTime.now());
    await box.putAt(index, updatedTodo);
    unsynced = true;
  }

  // Delete todo locally by index
  static Future deleteTodo(int index) async {
    await box.deleteAt(index);
    unsynced = true;
  }

  // Clear all todos locally
  static Future clearAllTodos() async {
    await box.clear();
    unsynced = false;
  }

  // Mark local data as synced
  static void markSynced() {
    unsynced = false;
  }
}