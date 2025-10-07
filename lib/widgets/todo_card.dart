import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // 日付フォーマット用パッケージ
import '../models/todo.dart';

class TodoCard extends StatelessWidget {
  final Todo todo; // 表示する Todo データ
  final VoidCallback? onToggle; // 完了トグル用コールバック（任意）
  final VoidCallback? onDelete; // 削除用コールバックを追加
  const TodoCard({super.key, required this.todo, this.onToggle, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      // 完了済みのタスクは色をグレーにする
      color: todo.isCompleted ? Colors.grey.shade400 : Colors.blue,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      // Stackを使ってウィジェットを重ねる
      child: Stack(
        children: [
          // 元々のカードの中身
          // PaddingとConstrainedBoxで最小の高さを確保しつつ、内容に応じて高さを可変にする
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 120),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ── 左端：チェックアイコン（タップでトグル）
                  IconButton(
                    iconSize: 32,
                    icon: Icon(
                      todo.isCompleted
                          ? Icons
                                .check_circle // チェック済み
                          : Icons.radio_button_unchecked, // 未チェック
                      color: Colors.white,
                    ),
                    onPressed: onToggle,
                  ),
                  const SizedBox(width: 8),
                  // ── テキスト群
                  Expanded(
                    // ↓Expandedを利用し、利用できる水平領域をすべて埋めるようにする
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          todo.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            // 完了済みのタスクには取り消し線を追加
                            decoration: todo.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        Text(
                          todo.detail,
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        Text(
                          DateFormat('M月d日(E)', 'ja').format(todo.dueDate),
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 右上に配置する削除ボタン
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: onDelete,
              tooltip: '削除', // アイコン長押しで表示されるテキスト
            ),
          ),
        ],
      ),
    );
  }
}
