import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/todo_model.dart';
import 'hive_todo_service.dart';

class FirebaseTodoService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final CollectionReference _todos = _db.collection("todos");

  static Future uploadTodo(TodoModel todo) async {
    if (todo.firebaseId == null) {
      final docRef = await _todos.add(todo.toMap());
      todo.firebaseId = docRef.id;

      final index = HiveTodoService.getTodos().indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        await HiveTodoService.updateTodo(index, todo);
      }
    } else {
      await _todos.doc(todo.firebaseId).set(todo.toMap(), SetOptions(merge: true));
    }
  }

  static Future deleteTodoFromFirebase(TodoModel todo) async {
    if (todo.firebaseId != null) {
      await _todos.doc(todo.firebaseId).delete();
    }
  }

  static Future<List<TodoModel>> fetchTodos(String userId) async {
    final snapshot = await _todos.where("userId", isEqualTo: userId).get();
    return snapshot.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      data["firebaseId"] = d.id;
      return TodoModel.fromMap(data);
    }).toList();
  }

  static Future syncToFirebase(String userId) async {
    final localTodos = HiveTodoService.getTodos();
    final cloudTodos = await fetchTodos(userId);

    final localIds = localTodos.map((t) => t.id).toSet();
    final cloudMap = {for (var t in cloudTodos) t.id: t};

    for (var todo in localTodos) {
      await uploadTodo(todo);
    }

    for (var cloudTodo in cloudTodos) {
      if (!localIds.contains(cloudTodo.id)) {
        await deleteTodoFromFirebase(cloudTodo);
      }
    }
  }

  static Future syncFromFirebase(String userId) async {
    final cloudTodos = await fetchTodos(userId);
    await HiveTodoService.clearAllTodos(); 

    for (var todo in cloudTodos) {
      await HiveTodoService.box.add(todo); 
    }

    HiveTodoService.markSynced(); 
  }
}