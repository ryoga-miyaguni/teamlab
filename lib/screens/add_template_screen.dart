import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/task_template.dart';

// テンプレート内の各タスクの入力を管理するためのヘルパークラス
class _TemplateTaskControllers {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController detailController = TextEditingController();
  final TextEditingController dayOffsetController = TextEditingController();

  void dispose() {
    titleController.dispose();
    detailController.dispose();
    dayOffsetController.dispose();
  }
}

class AddTemplateScreen extends StatefulWidget {
  // 編集対象のテンプレートを受け取れるようにする (任意)
  final TaskTemplate? template;

  const AddTemplateScreen({super.key, this.template});

  @override
  State<AddTemplateScreen> createState() => _AddTemplateScreenState();
}

class _AddTemplateScreenState extends State<AddTemplateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _templateNameController = TextEditingController();
  final List<_TemplateTaskControllers> _taskControllers = [];

  @override
  void initState() {
    super.initState();
    // 編集モードの場合、既存のデータをフォームに設定
    if (widget.template != null) {
      _templateNameController.text = widget.template!.name;
      for (var task in widget.template!.tasks) {
        final controllers = _TemplateTaskControllers();
        controllers.titleController.text = task.title;
        controllers.detailController.text = task.detail;
        controllers.dayOffsetController.text = task.dayOffset.toString();
        _taskControllers.add(controllers);
      }
    } else {
      // 新規作成モードの場合、最初から1つのタスク入力欄を用意
      _addNewTask();
    }
  }

  @override
  void dispose() {
    _templateNameController.dispose();
    for (var controller in _taskControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addNewTask() {
    setState(() {
      _taskControllers.add(_TemplateTaskControllers());
    });
  }

  void _removeTask(int index) {
    setState(() {
      _taskControllers[index].dispose();
      _taskControllers.removeAt(index);
    });
  }

  void _saveTemplate() {
    if (_formKey.currentState!.validate()) {
      final List<TemplateTask> tasks = [];
      for (var controller in _taskControllers) {
        tasks.add(
          TemplateTask(
            title: controller.titleController.text,
            detail: controller.detailController.text,
            dayOffset: int.parse(controller.dayOffsetController.text),
          ),
        );
      }

      final newTemplate = TaskTemplate(
        id: widget.template?.id, // 編集時は既存のIDを維持
        name: _templateNameController.text,
        tasks: tasks,
      );

      Navigator.of(context).pop(newTemplate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // 編集モードか新規作成モードかでタイトルを切り替え
        title: Text(widget.template == null ? 'テンプレート新規作成' : 'テンプレート編集'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveTemplate,
            tooltip: '保存',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _templateNameController,
              decoration: const InputDecoration(
                labelText: 'テンプレート名',
                hintText: '例：試験対策',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'テンプレート名を入力してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'タスクリスト',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ..._buildTaskFields(),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _addNewTask,
              icon: const Icon(Icons.add),
              label: const Text('タスクを追加'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTaskFields() {
    return _taskControllers.asMap().entries.map((entry) {
      int index = entry.key;
      _TemplateTaskControllers controllers = entry.value;
      return Card(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'タスク ${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: controllers.titleController,
                decoration: const InputDecoration(labelText: 'タイトル'),
                keyboardType: TextInputType.text,
                validator: (v) => v!.isEmpty ? '入力してください' : null,
              ),
              TextFormField(
                controller: controllers.detailController,
                decoration: const InputDecoration(labelText: '詳細'),
                keyboardType: TextInputType.text,
                maxLines: 3,
                validator: (v) => v!.isEmpty ? '入力してください' : null,
              ),
              TextFormField(
                controller: controllers.dayOffsetController,
                decoration: const InputDecoration(
                  labelText: '基準日からの日数',
                  hintText: '例: 0, 1',
                ),
                keyboardType: TextInputType.numberWithOptions(
                  signed: true,
                ), // 符号付き数値を許可
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?[0-9]*')),
                ],
                validator: (v) => v!.isEmpty ? '入力してください' : null,
              ),
              if (_taskControllers.length > 1)
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _removeTask(index),
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();
  }
}
