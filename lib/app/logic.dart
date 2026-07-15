// =============================================================
// logic.dart
// しりとりの計算部分（純粋なロジック）。
//   ・ひらがな判定
//   ・先頭/末尾の文字（しりとりでつなぐ文字）の取得
//   ・「ん」で終わるか、前の語につながるか
//   ・CPUの単語選び
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math';

// 小さいかな → 大きいかな の対応（末尾が「ょ」などのときに使う）。
const Map<String, String> _smallToLarge = {
  'ぁ': 'あ', 'ぃ': 'い', 'ぅ': 'う', 'ぇ': 'え', 'ぉ': 'お',
  'ゃ': 'や', 'ゅ': 'ゆ', 'ょ': 'よ', 'ゎ': 'わ', 'っ': 'つ',
};

// 文字列がすべてひらがな（と長音符ー）でできているか。
bool isHiragana(String word) {
  if (word.isEmpty) return false;
  for (final code in word.runes) {
    final isKana = code >= 0x3041 && code <= 0x3096; // ぁ〜ゖ
    final isProlonged = code == 0x30FC; // ー
    if (!isKana && !isProlonged) return false;
  }
  return true;
}

// しりとりで「次につなぐ」文字（末尾の文字）を返す。
//   ・長音符「ー」で終わる場合は、その前の文字を使う（例：ぎたー → た）
//   ・小さいかな（ょ等）は大きいかなに直す（例：きょ → よ）
String lastKana(String word) {
  if (word.isEmpty) return '';
  var ch = word.substring(word.length - 1);
  // 長音符なら1つ前の文字を見る
  if (ch == 'ー' && word.length >= 2) {
    ch = word.substring(word.length - 2, word.length - 1);
  }
  return _smallToLarge[ch] ?? ch;
}

// 先頭の文字を返す。
String firstKana(String word) => word.isEmpty ? '' : word.substring(0, 1);

// 「ん」で終わるか。
bool endsWithN(String word) => word.isNotEmpty && word.endsWith('ん');

// next が prev につながるか（prevの末尾＝nextの先頭）。
bool connects(String prev, String next) {
  if (prev.isEmpty || next.isEmpty) return false;
  return lastKana(prev) == firstKana(next);
}

// CPUの単語を選ぶ。
//   required … 始まりとして要求される文字
//   used     … すでに使われた単語
// 条件に合う単語をランダムに1つ返す。無ければ null（CPUの負け）。
String? chooseCpuWord(
  List<String> dictionary,
  String required,
  Set<String> used,
  Random random,
) {
  final candidates = dictionary
      .where((w) =>
          firstKana(w) == required && !used.contains(w) && !endsWithN(w))
      .toList();
  if (candidates.isEmpty) return null;
  return candidates[random.nextInt(candidates.length)];
}
