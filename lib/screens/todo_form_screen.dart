import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../services/hive_todo_service.dart';
import '../widgets/rounded_field.dart';
import '../widgets/custom_app_bar.dart';
import '../services/user_prefs.dart';

class TodoFormScreen extends StatefulWidget {
  final TodoModel? todo;
  final int? index;

  const TodoFormScreen({super.key, this.todo, this.index});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  late TextEditingController titleController;
  late TextEditingController descController;

  bool get isEdit => widget.todo != null;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.todo?.title ?? "");
    descController = TextEditingController(
      text: widget.todo?.description ?? "",
    );
  }

  void saveTodo() async {
    final currentUser = UserPrefs.getUser();
    if (currentUser == null) return;

    final trimmedTitle = titleController.text.trim();
    if (trimmedTitle.isEmpty) return;

    if (isEdit) {
      final updated = widget.todo!.copyWith(
        title: trimmedTitle,
        description: descController.text.trim(),
        updatedAt: DateTime.now(),
      );
      await HiveTodoService.updateTodo(widget.index!, updated);
    } else {
      final todo = TodoModel(
        id: DateTime.now().millisecondsSinceEpoch,
        title: trimmedTitle,
        description: descController.text.trim(),
        userId: currentUser.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await HiveTodoService.addTodo(todo);
    }

    if (context.mounted) Navigator.pop(context, true);
  }

  void deleteTodo() async {
    if (widget.index == null) return;
    await HiveTodoService.deleteTodo(widget.index!);
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildMyAppBar(
        title: isEdit ? "Edit TODO" : "Add TODO",
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: saveTodo),
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: deleteTodo,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LabeledInputField(
              label: "Title",
              controller: titleController,
              keyboard: TextInputType.text,
              hint: "Title",
            ),
            const SizedBox(height: 12),
            Expanded(
              child: LabeledInputField(
                label: "Description",
                expands: true,
                controller: descController,
                keyboard: TextInputType.multiline,
                hint: "Write details...",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
