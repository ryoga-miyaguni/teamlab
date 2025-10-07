import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';
import '../widgets/todo_card.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key, required this.todoService});

  final TodoService todoService;

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  List<Todo> _archivedTodos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadArchivedTodos();
  }

  Future<void> _loadArchivedTodos() async {
    final allTodos = await widget.todoService.getTodos();
    if (mounted) {
      setState(() {
        _archivedTodos = allTodos.where((todo) => todo.isCompleted).toList();
        _isLoading = false;
      });
    }
  }

  // タスクを未完了に戻してリストから削除する
  Future<void> _restoreTodo(Todo todo) async {
    final allTodos = await widget.todoService.getTodos();
    final index = allTodos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      allTodos[index] = todo.copyWith(isCompleted: false);
      await widget.todoService.saveTodos(allTodos);

      // 画面を更新
      await _loadArchivedTodos();

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('「${todo.title}」をリストに戻しました')));
      }
    }
  }

  // アーカイブされたすべてのタスクを削除する
  Future<void> _deleteAllArchived() async {
    if (_archivedTodos.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('削除するタスクがありません')));
      }
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('すべてのアーカイブを削除'),
        content: const Text('完了済みのタスクをすべて完全に削除します。\nこの操作は元に戻せません。よろしいですか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('すべて削除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final allTodos = await widget.todoService.getTodos();
      // 未完了のタスクだけを残す
      allTodos.removeWhere((todo) => todo.isCompleted);
      await widget.todoService.saveTodos(allTodos);

      // 画面を更新
      await _loadArchivedTodos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('アーカイブ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _deleteAllArchived,
            tooltip: 'すべて削除',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _archivedTodos.isEmpty
          ? const Center(child: Text('完了済みのタスクはありません'))
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _archivedTodos.length,
              itemBuilder: (context, index) {
                final todo = _archivedTodos[index];
                return Tooltip(
                  message: 'タップしてリストに戻す',
                  child: GestureDetector(
                    onTap: () => _restoreTodo(todo),
                    child: AbsorbPointer(
                      // TodoCard自体のタップは無効化
                      child: TodoCard(todo: todo),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
