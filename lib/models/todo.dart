import 'package:uuid/uuid.dart'; // 一意なIDを生成するライブラリ

class Todo {
  // ❗️ 文字列idを追加してみましょう
  final String id; // タスクのID
  final String title; // タスクのタイトル（例：「レポートを書く」）
  final String detail; // タスクの詳細（例：「心理学のレポート、2000字」）
  final DateTime dueDate; // 期日（例：DateTime(2025, 4, 1)）
  final bool isCompleted; // チェック済みかどうか（true: 完了, false: 未完了）

  final String? nextTodoId; // このタスク完了後に表示される次のタスクのID
  final String? groupId; // タスクが属するグループのID
  final bool isVisible; // このタスクがリストに表示されるか

  Todo({
    String? id, // IDが指定されない場合は自動生成
    required this.title, // タイトルは必須
    required this.detail, // 詳細も必須
    required this.dueDate, // 期日も必須
    this.isCompleted = false, // デフォルトは「未完了」

    this.nextTodoId,
    this.groupId,
    this.isVisible = true, // デフォルトは「表示」
  }) : id = id ?? const Uuid().v4(); // IDの自動生成

  // 既存のTodoを一部変更したコピーを作成するメソッド
  Todo copyWith({
    String? title,
    String? detail,
    DateTime? dueDate,
    bool? isCompleted,
    String? nextTodoId,
    String? groupId,
    bool? isVisible,
  }) {
    return Todo(
      id: id, // IDは変更しない
      title: title ?? this.title, // ❗️ 新しいタイトルまたは元のタイトルを設定してみましょう
      detail: detail ?? this.detail, // ❗️ 新しい詳細または元の詳細を設定してみましょう
      dueDate: dueDate ?? this.dueDate, // ❗️ 新しい期日または元の期日を設定してみましょう
      isCompleted: isCompleted ?? this.isCompleted, // ❗️ 新しい状態または元の状態を設定してみましょう
      nextTodoId: nextTodoId ?? this.nextTodoId,
      groupId: groupId ?? this.groupId,
      isVisible: isVisible ?? this.isVisible,
    );
  }
}
