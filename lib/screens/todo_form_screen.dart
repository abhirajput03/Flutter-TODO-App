import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../services/hive_todo_service.dart';
import 'package:first_flutter_app/widgets/rounded_field.dart';

import '../widgets/custom_app_bar.dart';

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

  void saveTodo() {
    if (titleController.text.trim().isEmpty) return;

    if (isEdit) {
      final updated = TodoModel(
        id: widget.todo!.id,
        title: titleController.text.trim(),
        description: descController.text.trim(),
      );
      HiveTodoService.updateTodo(widget.index!, updated);
    } else {
      final todo = TodoModel(
        id: DateTime.now().millisecondsSinceEpoch,
        title: titleController.text.trim(),
        description: descController.text.trim(),
      );
      HiveTodoService.addTodo(todo);
    }

    Navigator.pop(context, true);
  }

  void deleteTodo() {
    if (widget.index == null) return;

    HiveTodoService.deleteTodo(widget.index!);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: buildMyAppBar(
          title: isEdit ? "Edit TODO" : "Add TODO",
          actions: [
            if (!isEdit)
              IconButton(icon: const Icon(Icons.check), onPressed: saveTodo),

            if (isEdit) ...[
              IconButton(icon: const Icon(Icons.check), onPressed: saveTodo),
              IconButton(icon: const Icon(Icons.delete_outline),onPressed: deleteTodo),
            ],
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
      ),
    );
  }
}
