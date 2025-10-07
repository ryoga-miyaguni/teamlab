import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../services/todo_service.dart';
import '../widgets/todo_list.dart';
import 'template_list_screen.dart';
import 'add_todo_screen.dart';
import 'archive_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key, required this.todoService});

  final TodoService todoService;

  @override
  ListScreenState createState() => ListScreenState();
}

class ListScreenState extends State<ListScreen> {
  // TodoList の状態を操作するためのキー
  final GlobalKey<TodoListState> _todoListKey = GlobalKey<TodoListState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TODOリスト'),
        actions: [
          // アーカイブ画面への遷移ボタン
          IconButton(
            icon: const Icon(Icons.archive_outlined),
            tooltip: 'アーカイブ',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ArchiveScreen(todoService: widget.todoService),
                ),
              );
              // アーカイブ画面から戻ってきたらリストをリフレッシュ
              _todoListKey.currentState?.reloadData();
            },
          ),
          // 右上にテンプレート管理画面への遷移ボタンを追加
          IconButton(
            icon: const Icon(Icons.description_outlined),
            tooltip: 'テンプレート管理',
            onPressed: () async {
              // テンプレート画面から戻ってきた結果を受け取る
              final updated = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TemplateListScreen(todoService: widget.todoService),
                ),
              );
              // もし更新があったら(trueが返されたら)リストを再描画
              if (updated == true) {
                // TodoListの状態をリフレッシュするために、reloadDataを呼び出す
                _todoListKey.currentState?.reloadData();
              }
            },
          ),
        ],
      ),
      body: TodoList(
        key: _todoListKey,
        todoService: widget.todoService,
      ), // TodoList ウィジェットを配置
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // 画面遷移し、戻ってきたら結果（新規 Todo）を受け取る
          final newTodo = await Navigator.push<Todo>(
            context,
            MaterialPageRoute(builder: (context) => const AddTodoScreen()),
          );

          // 新しいTodoが返ってきたら、TodoListの状態を更新
          if (newTodo != null) {
            _todoListKey.currentState?.addTodo(newTodo);
          }
        },
        backgroundColor: const Color.fromARGB(
          255,
          0,
          0,
          255,
        ), // ボタンの背景色（RGBAでも指定できます）
        foregroundColor: Colors.white, // アイコンやテキストなど、ボタン内の要素の色
        child: const Icon(Icons.add), // Flutter標準の「＋」アイコン
      ),
    );
  }
}
