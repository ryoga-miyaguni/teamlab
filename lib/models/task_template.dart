import 'package:uuid/uuid.dart';

/// テンプレート内の個々のタスク設定を表すモデル
class TemplateTask {
  final String title;
  final String detail;
  final int dayOffset; // 基準日からの日数オフセット

  TemplateTask({
    required this.title,
    required this.detail,
    required this.dayOffset,
  });
}

/// 一連のタスクの「ひな形」を表すモデル
class TaskTemplate {
  final String id;
  final String name; // テンプレート名（例：「出張準備」）
  final List<TemplateTask> tasks; // テンプレートに含まれるタスクのリスト

  TaskTemplate({String? id, required this.name, required this.tasks})
    : id = id ?? const Uuid().v4();
}
