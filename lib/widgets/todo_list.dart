import 'package:flutter/material.dart';

import '../models/task_group.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';
import '../widgets/todo_card.dart';

class TodoList extends StatefulWidget {
  const TodoList({super.key, required this.todoService});

  final TodoService todoService;

  @override
  State<TodoList> createState() => TodoListState();
}

class TodoListState extends State<TodoList> {
  List<Todo> _todos = [];
  List<TaskGroup> _groups = [];
  bool _isLoading = true;

  // 表示用にデータを整理するための変数
  Map<String, List<Todo>> _groupedTodos = {};
  List<Todo> _standaloneTodos = [];

  @override
  void initState() {
    super.initState();
    _loadData(); // データ読み込み
  }

  // データを再読み込みして画面を更新するための公開メソッド
  void reloadData() {
    _loadData();
  }

  Future<void> _loadData() async {
    // TodoとGroupの両方を読み込む
    final loadedTodos = await widget.todoService.getTodos();
    final loadedGroups = await widget.todoService.getTaskGroups();
    setState(() {
      _todos = loadedTodos;
      _groups = loadedGroups;
      _processTodos(); // 読み込んだデータを表示用に整理
      _isLoading = false;
    });
  }

  // Todoをグループごと、または単独タスクに分類する
  void _processTodos() {
    // 表示可能(isVisible)で、かつ未完了(!isCompleted)のタスクのみをフィルタリング
    final visibleTodos = _todos
        .where((todo) => todo.isVisible && !todo.isCompleted)
        .toList();

    final grouped = <String, List<Todo>>{};
    final standalone = <Todo>[];

    for (final todo in visibleTodos) {
      if (todo.groupId != null) {
        grouped.putIfAbsent(todo.groupId!, () => []).add(todo);
      } else {
        standalone.add(todo);
      }
    }
    _groupedTodos = grouped;
    _standaloneTodos = standalone;
  }

  // 追加画面から呼ばれる
  void addTodo(Todo newTodo) async {
    setState(() {
      _todos.add(newTodo);
      _processTodos(); // 表示用のリストを再分類・更新する
    });
    await widget.todoService.saveTodos(_todos);
  }

  // Todoの完了状態を切り替える
  Future<void> _toggleTodoStatus(Todo todo) async {
    // リスト内のTodoのインデックスを探す
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      setState(() {
        // 1. 完了状態を反転させた新しいTodoで置き換える
        final updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);
        _todos[index] = updatedTodo;

        // 2. 連続タスクのロジック
        // タスクが「未完了」から「完了」になり、かつ次のタスクIDが設定されている場合
        if (updatedTodo.isCompleted && updatedTodo.nextTodoId != null) {
          // 3. 次のタスクを探して表示状態(isVisible)を true にする
          final nextTodoIndex = _todos.indexWhere(
            (t) => t.id == updatedTodo.nextTodoId,
          );
          if (nextTodoIndex != -1) {
            _todos[nextTodoIndex] = _todos[nextTodoIndex].copyWith(
              isVisible: true,
            );
          }
        }
        // 4. 表示用のリストを再構築する
        _processTodos();
      });
      // 5. 変更を保存する
      await widget.todoService.saveTodos(_todos);
    }
  }

  // 削除ボタンから呼ばれる
  Future<void> _showDeleteConfirmationDialog(Todo todo) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('タスクの削除'),
          content: Text('「${todo.title}」を本当に削除しますか？'),
          actions: <Widget>[
            TextButton(
              child: const Text('キャンセル'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('削除', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(context).pop(); // ダイアログを閉じる
                setState(() {
                  _todos.removeWhere((t) => t.id == todo.id);
                  _processTodos(); // 表示を更新するために再分類
                });
                await widget.todoService.saveTodos(_todos);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 表示するウィジェットのリストを動的に構築
    final List<Widget> listItems = [];

    // 1. グループ化されたタスクを追加 (ExpansionTile)
    _groupedTodos.forEach((groupId, todosInGroup) {
      // 進捗度計算
      final allTasksInGroup = _todos
          .where((t) => t.groupId == groupId)
          .toList();
      final totalCount = allTasksInGroup.length;
      final completedCount = allTasksInGroup.where((t) => t.isCompleted).length;

      final group = _groups.firstWhere(
        (g) => g.id == groupId,
        orElse: () => TaskGroup(name: '不明なグループ', templateName: ''),
      );
      listItems.add(
        ExpansionTile(
          title: Text(
            group.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('テンプレート: ${group.templateName}'),
          initiallyExpanded: true, // 最初から開いておく
          children: todosInGroup.map((todo) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              // Columnを使って、複数のウィジェットを縦に並べる
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch, // 子要素を水平方向に引き伸ばす
                children: [
                  TodoCard(
                    todo: todo,
                    onToggle: () => _toggleTodoStatus(todo),
                    onDelete: () => _showDeleteConfirmationDialog(todo),
                  ),
                  const SizedBox(height: 8), // カードと文字の間に少し余白を追加
                  // --- 次のタスク名と進捗度を表示 ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 次のタスク名
                      Expanded(
                        child: Text(
                          '次のタスク: ${todo.nextTodoId != null ? _todos.firstWhere(
                                  (t) => t.id == todo.nextTodoId,
                                  orElse: () => Todo(title: 'なし', detail: '', dueDate: DateTime.now()),
                                ).title : 'なし'}',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // 進捗度
                      Text(
                        // 計算した進捗度を表示
                        '進捗: $completedCount / $totalCount',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      );
    });

    // 2. 単独のタスクを追加
    for (final todo in _standaloneTodos) {
      listItems.add(
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TodoCard(
            todo: todo,
            onToggle: () => _toggleTodoStatus(todo),
            onDelete: () => _showDeleteConfirmationDialog(todo),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: listItems.length,
      itemBuilder: (context, index) => listItems[index],
    );
  }
}
