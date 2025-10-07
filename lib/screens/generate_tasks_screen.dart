import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task_group.dart';
import '../models/task_template.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';

class GenerateTasksScreen extends StatefulWidget {
  const GenerateTasksScreen({
    super.key,
    required this.template,
    required this.todoService,
  });

  final TaskTemplate template;
  final TodoService todoService;

  @override
  State<GenerateTasksScreen> createState() => _GenerateTasksScreenState();
}

class _GenerateTasksScreenState extends State<GenerateTasksScreen> {
  final _formKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController();
  final _dateController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _groupNameController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _generateTasks() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 1. 新しいタスクグループを作成
    final newGroup = TaskGroup(
      name: _groupNameController.text,
      templateName: widget.template.name,
    );

    // 2. テンプレートを元にTodoリストを生成
    final List<Todo> generatedTodos = [];
    for (int i = 0; i < widget.template.tasks.length; i++) {
      final templateTask = widget.template.tasks[i];
      final newTodo = Todo(
        title: templateTask.title,
        detail: templateTask.detail,
        dueDate: _selectedDate!.add(Duration(days: templateTask.dayOffset)),
        groupId: newGroup.id,
        isVisible: i == 0, // 最初のタスクのみ表示
      );
      generatedTodos.add(newTodo);
    }

    // 3. Todoを連結 (nextTodoIdを設定)
    for (int i = 0; i < generatedTodos.length - 1; i++) {
      final currentTodo = generatedTodos[i];
      final nextTodo = generatedTodos[i + 1];
      // copyWithを使ってnextTodoIdを更新
      generatedTodos[i] = currentTodo.copyWith(nextTodoId: nextTodo.id);
    }

    // 4. 既存のデータとマージして保存
    final allGroups = await widget.todoService.getTaskGroups();
    allGroups.add(newGroup);
    await widget.todoService.saveTaskGroups(allGroups);

    final allTodos = await widget.todoService.getTodos();
    allTodos.addAll(generatedTodos);
    await widget.todoService.saveTodos(allTodos);

    if (!mounted) return;
    // 2階層分戻ってメインリストに更新を通知
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('「${widget.template.name}」から生成')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _groupNameController,
              decoration: const InputDecoration(
                labelText: 'グループ名',
                hintText: '例：日本文学',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? '入力してください' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'スタート日',
                hintText: 'タスクを始める日を選択してください',
                border: OutlineInputBorder(),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() {
                    _selectedDate = picked;
                    _dateController.text = DateFormat('y/M/d').format(picked);
                  });
                }
              },
              validator: (v) => v!.isEmpty ? '選択してください' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _generateTasks,
              icon: const Icon(Icons.check),
              label: const Text('追加'),
            ),
          ],
        ),
      ),
    );
  }
}
