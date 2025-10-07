import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamlab/main.dart'; // main.dart をインポート
import 'package:teamlab/services/todo_service.dart'; // TodoService をインポート

void main() {
  testWidgets('ListScreen shows a title and a floating action button', (
    WidgetTester tester,
  ) async {
    // --- テストの準備 ---
    // 1. テスト用の SharedPreferences のダミーデータを設定
    SharedPreferences.setMockInitialValues({});

    // 2. SharedPreferences と TodoService のインスタンスを作成
    final prefs = await SharedPreferences.getInstance();
    final todoService = TodoService(prefs);

    // --- テストの実行 ---
    // 3. MyApp ウィジェットをビルド（todoService を渡す）
    await tester.pumpWidget(MyApp(todoService: todoService));

    // --- テストの検証 ---
    // アプリのタイトルが 'TODOリスト' であることを確認
    expect(find.text('TODOリスト'), findsOneWidget);

    // 追加ボタン（FloatingActionButton）が存在することを確認
    await tester.tap(find.byIcon(Icons.add));
  });
}
