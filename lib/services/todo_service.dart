import 'dart:convert'; // JSONデータの変換用
import 'package:shared_preferences/shared_preferences.dart'; // データ保存用
import '../models/todo.dart'; // 作成したTodoクラスを使用
import '../models/task_group.dart';
import '../models/task_template.dart';

class TodoService {
  static const String _todosKey = 'todos'; // Todo保存時のキー名
  static const String _templatesKey = 'task_templates'; // Template保存時のキー名
  static const String _groupsKey = 'task_groups'; // Group保存時のキー名
  final SharedPreferences _prefs; // データ保存の仕組み

  TodoService(this._prefs);

  // 保存されているTODOリストを読み込む（非同期処理）
  Future<List<Todo>> getTodos() async {
    // 保存されているJSONデータを取得
    final String? todosJson = _prefs.getString(_todosKey);

    // データがない場合は空のリストを返す
    if (todosJson == null) return [];

    // JSON文字列をDartのオブジェクトに変換
    final List<dynamic> decoded = jsonDecode(todosJson);

    // 各データをTodoオブジェクトに変換してリストにする
    return decoded
        .map(
          (json) => Todo(
            id: json['id'],
            title: json['title'],
            detail: json['detail'] ?? '', // detailがない場合は空文字
            dueDate: DateTime.parse(
              json['dueDate'] ?? DateTime.now().toIso8601String(),
            ), // dueDateがない場合は現在日時
            isCompleted: json['isCompleted'],
            nextTodoId: json['nextTodoId'], // nullの場合もある
            groupId: json['groupId'], // nullの場合もある
            isVisible: json['isVisible'] ?? true, // 保存されていなければtrue
          ),
        )
        .toList();
  }

  // TODOリストを保存する（非同期処理）
  Future<void> saveTodos(List<Todo> todos) async {
    // TodoオブジェクトをJSONに変換できる形に変換
    final List<Map<String, dynamic>> jsonData = todos
        .map(
          (todo) => {
            'id': todo.id,
            'title': todo.title,
            'detail': todo.detail,
            'dueDate': todo.dueDate
                .toIso8601String(), // DateTimeをISO8601形式の文字列に変換
            'isCompleted': todo.isCompleted,
            'nextTodoId': todo.nextTodoId,
            'groupId': todo.groupId,
            'isVisible': todo.isVisible,
          },
        )
        .toList();

    // JSON文字列に変換
    final String encoded = jsonEncode(jsonData);

    // 変換した文字列を保存
    await _prefs.setString(_todosKey, encoded);
  }

  // --- テンプレートの保存・読み込み ---

  Future<List<TaskTemplate>> getTaskTemplates() async {
    final String? templatesJson = _prefs.getString(_templatesKey);
    if (templatesJson == null) return [];

    final List<dynamic> decoded = jsonDecode(templatesJson);
    return decoded.map((json) {
      final List<dynamic> tasksJson = json['tasks'] ?? [];
      final tasks = tasksJson
          .map(
            (taskJson) => TemplateTask(
              title: taskJson['title'],
              detail: taskJson['detail'],
              dayOffset: taskJson['dayOffset'],
            ),
          )
          .toList();
      return TaskTemplate(id: json['id'], name: json['name'], tasks: tasks);
    }).toList();
  }

  Future<void> saveTaskTemplates(List<TaskTemplate> templates) async {
    final List<Map<String, dynamic>> jsonData = templates
        .map(
          (template) => {
            'id': template.id,
            'name': template.name,
            'tasks': template.tasks
                .map(
                  (task) => {
                    'title': task.title,
                    'detail': task.detail,
                    'dayOffset': task.dayOffset,
                  },
                )
                .toList(),
          },
        )
        .toList();
    final String encoded = jsonEncode(jsonData);
    await _prefs.setString(_templatesKey, encoded);
  }

  // --- グループの保存・読み込み ---

  Future<List<TaskGroup>> getTaskGroups() async {
    final String? groupsJson = _prefs.getString(_groupsKey);
    if (groupsJson == null) return [];

    final List<dynamic> decoded = jsonDecode(groupsJson);
    return decoded
        .map(
          (json) => TaskGroup(
            id: json['id'],
            name: json['name'],
            templateName: json['templateName'],
          ),
        )
        .toList();
  }

  Future<void> saveTaskGroups(List<TaskGroup> groups) async {
    final List<Map<String, dynamic>> jsonData = groups
        .map(
          (group) => {
            'id': group.id,
            'name': group.name,
            'templateName': group.templateName,
          },
        )
        .toList();
    final String encoded = jsonEncode(jsonData);
    await _prefs.setString(_groupsKey, encoded);
  }
}
