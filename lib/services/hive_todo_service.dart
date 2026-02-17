import 'package:hive/hive.dart';
import '../models/todo_model.dart';

class HiveTodoService {
  static final Box<TodoModel> box = Hive.box<TodoModel>("todos");

  static List<TodoModel> getTodos() {
    return box.values.toList();
  }

  static Future addTodo(TodoModel todo) async {
    await box.add(todo);
  }

  static Future deleteTodo(int index) async {
    await box.deleteAt(index);
  }

  static Future updateTodo(int index, TodoModel todo) async {
    await box.putAt(index, todo);
  }
  
}
