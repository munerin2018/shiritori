// ロジック（logic.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:shiritori/app/logic.dart';

void main() {
  group('ひらがな判定', () {
    test('ひらがなのみ true', () {
      expect(isHiragana('りんご'), isTrue);
      expect(isHiragana('ぎたー'), isTrue); // 長音符OK
    });
    test('漢字や英字は false', () {
      expect(isHiragana('林檎'), isFalse);
      expect(isHiragana('apple'), isFalse);
      expect(isHiragana(''), isFalse);
    });
  });

  group('つなぐ文字', () {
    test('末尾の文字を返す', () {
      expect(lastKana('りんご'), 'ご');
    });
    test('長音符は前の文字を使う', () {
      expect(lastKana('ぎたー'), 'た');
    });
    test('小さいかなは大きいかなに直す', () {
      expect(lastKana('きんぎょ'), 'よ');
    });
    test('先頭の文字', () {
      expect(firstKana('りんご'), 'り');
    });
  });

  group('ルール判定', () {
    test('「ん」で終わるか', () {
      expect(endsWithN('みかん'), isTrue);
      expect(endsWithN('りんご'), isFalse);
    });
    test('つながるか（末尾＝先頭）', () {
      expect(connects('りんご', 'ごりら'), isTrue);
      expect(connects('りんご', 'さる'), isFalse);
    });
  });

  group('CPUの単語選び', () {
    const dict = ['ごりら', 'ごま', 'さる', 'みかん'];
    test('要求文字で始まり、未使用・「ん」以外を選ぶ', () {
      final w = chooseCpuWord(dict, 'ご', {}, Random(1));
      expect(w == 'ごりら' || w == 'ごま', isTrue);
    });
    test('使用済みは除外', () {
      final w = chooseCpuWord(dict, 'ご', {'ごりら'}, Random(1));
      expect(w, 'ごま');
    });
    test('候補が無ければnull', () {
      expect(chooseCpuWord(dict, 'ぬ', {}, Random(1)), isNull);
    });
  });
}
