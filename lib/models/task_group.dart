import 'package:uuid/uuid.dart';

/// テンプレートから生成された一連のタスクをまとめる「グループ」を表すモデル
class TaskGroup {
  final String id;
  final String name; // ユーザーが設定したグループ名（例：「日本文学」）
  final String templateName; // 元になったテンプレートの名前

  TaskGroup({String? id, required this.name, required this.templateName})
    : id = id ?? const Uuid().v4();
}
