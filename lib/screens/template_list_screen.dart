import 'package:flutter/material.dart';
import '../models/task_template.dart';
import '../services/todo_service.dart';
import 'add_template_screen.dart';
import 'generate_tasks_screen.dart';

class TemplateListScreen extends StatefulWidget {
  const TemplateListScreen({super.key, required this.todoService});

  final TodoService todoService;

  @override
  State<TemplateListScreen> createState() => _TemplateListScreenState();
}

class _TemplateListScreenState extends State<TemplateListScreen> {
  List<TaskTemplate> _templates = [];
  bool _isLoading = true;
  bool _isDirty = false; // 画面内でデータ変更があったかを示すフラグ

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    final templates = await widget.todoService.getTaskTemplates();
    setState(() {
      _templates = templates;
      _isLoading = false;
    });
  }

  // テンプレートを編集する処理
  Future<void> _editTemplate(int index, TaskTemplate template) async {
    // 編集画面に遷移し、更新されたテンプレートを受け取る
    final updatedTemplate = await Navigator.push<TaskTemplate>(
      context,
      MaterialPageRoute(
        builder: (context) => AddTemplateScreen(template: template),
      ),
    );

    if (updatedTemplate != null) {
      setState(() {
        _templates[index] = updatedTemplate;
        _isDirty = true;
      });
      await widget.todoService.saveTaskTemplates(_templates);
    }
  }

  // テンプレートを削除する処理
  Future<void> _deleteTemplate(TaskTemplate template) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('テンプレートの削除'),
        content: Text('「${template.name}」を本当に削除しますか？\nこの操作は元に戻せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('削除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _templates.removeWhere((t) => t.id == template.id);
        _isDirty = true;
      });
      await widget.todoService.saveTaskTemplates(_templates);
    }
  }

  @override
  Widget build(BuildContext context) {
    // WillPopScopeを使って、戻るボタンが押されたときの動作を制御
    return WillPopScope(
      onWillPop: () async {
        // 変更があった場合、呼び出し元に true を返して画面を閉じる
        Navigator.of(context).pop(_isDirty);
        return false; // WillPopScopeによる自動のpopを防ぐ
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('テンプレート管理')),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _templates.isEmpty
            ? const Center(
                child: Text(
                  'テンプレートがありません。\n右下のボタンから作成できます。',
                  textAlign: TextAlign.center,
                ),
              )
            : ListView.builder(
                itemCount: _templates.length,
                itemBuilder: (context, index) {
                  final template = _templates[index];
                  return ListTile(
                    leading: const Icon(Icons.description),
                    title: Text(template.name),
                    subtitle: Text('${template.tasks.length}個のタスク'),
                    // 「このテンプレートを使う」ためのタップ領域
                    onTap: () async {
                      final result = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GenerateTasksScreen(
                            template: template,
                            todoService: widget.todoService,
                          ),
                        ),
                      );
                      if (result == true && mounted) {
                        Navigator.of(context).pop(true);
                      }
                    },
                    // 編集・削除メニュー
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editTemplate(index, template);
                        } else if (value == 'delete') {
                          _deleteTemplate(template);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: ListTile(
                            leading: Icon(Icons.edit),
                            title: Text('編集'),
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: ListTile(
                            leading: Icon(Icons.delete, color: Colors.red),
                            title: Text(
                              '削除',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            // 新規作成画面へ遷移し、結果(新しいテンプレート)を受け取る
            final newTemplate = await Navigator.push<TaskTemplate>(
              context,
              MaterialPageRoute(
                builder: (context) => const AddTemplateScreen(),
              ),
            );

            // 新しいテンプレートが作成された場合
            if (newTemplate != null) {
              setState(() {
                _templates.add(newTemplate);
                _isDirty = true; // データが変更されたことを記録
              });
              await widget.todoService.saveTaskTemplates(_templates);
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
