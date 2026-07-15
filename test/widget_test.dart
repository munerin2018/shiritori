// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:shiritori/main.dart';

void main() {
  testWidgets('開始語と入力欄が表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const ShiritoriApp());
    await tester.pump();

    // CPUの開始語「しりとり」が表示される
    expect(find.textContaining('しりとり'), findsWidgets);
    expect(find.text('送信'), findsOneWidget);
  });
}
