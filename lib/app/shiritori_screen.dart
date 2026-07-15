// =============================================================
// shiritori_screen.dart
// しりとり本体（画面・進行）。
//   ・CPUの開始語に続けて、プレイヤーが語を入力
//   ・末尾の文字でつなぐ／「ん」で終わると負け／既出は禁止
//   ・CPUが続けられなくなったらプレイヤーの勝ち
// 判定計算は logic.dart、CPUの語は dictionary.dart に分けています。
// =============================================================

import 'dart:math';

import 'package:flutter/material.dart';

import 'dictionary.dart';
import 'logic.dart';

// しりとりの1手（だれが言ったか）
class Turn {
  final String word;
  final bool byPlayer;
  const Turn(this.word, this.byPlayer);
}

class ShiritoriScreen extends StatefulWidget {
  const ShiritoriScreen({super.key});

  @override
  State<ShiritoriScreen> createState() => _ShiritoriScreenState();
}

class _ShiritoriScreenState extends State<ShiritoriScreen> {
  final Random _random = Random();
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  final List<Turn> _chain = [];
  final Set<String> _used = {};
  String _required = ''; // 次の語の先頭に必要な文字
  String _message = '';
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _newGame() {
    _chain.clear();
    _used.clear();
    _gameOver = false;
    // CPUの開始語
    const first = 'しりとり';
    _chain.add(const Turn(first, false));
    _used.add(first);
    _required = lastKana(first);
    _message = '「$_required」から始まる言葉を入力してね';
    _input.clear();
    setState(() {});
  }

  void _submit() {
    if (_gameOver) return;
    final word = _input.text.trim();

    // 入力チェック
    if (!isHiragana(word)) {
      setState(() => _message = 'ひらがなで入力してね');
      return;
    }
    if (firstKana(word) != _required) {
      setState(() => _message = '「$_required」で始まる言葉だよ');
      return;
    }
    if (_used.contains(word)) {
      setState(() => _message = 'その言葉はもう使ったよ');
      return;
    }

    // プレイヤーの語を追加
    _chain.add(Turn(word, true));
    _used.add(word);
    _input.clear();

    // 「ん」で終わったら負け
    if (endsWithN(word)) {
      _endGame('「ん」がついた！あなたの負け…😢');
      return;
    }

    // CPUの番
    _required = lastKana(word);
    final cpu = chooseCpuWord(dictionary, _required, _used, _random);
    if (cpu == null) {
      _endGame('CPUは続けられない！あなたの勝ち🎉');
      return;
    }
    _chain.add(Turn(cpu, false));
    _used.add(cpu);
    _required = lastKana(cpu);
    _message = '「$_required」から始まる言葉を入力してね';

    setState(() {});
    _scrollToBottom();
  }

  void _endGame(String msg) {
    setState(() {
      _gameOver = true;
      _message = msg;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    // 描画後にいちばん下までスクロール
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('しりとり'),
        actions: [
          IconButton(
            onPressed: _newGame,
            icon: const Icon(Icons.refresh),
            tooltip: '最初から',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildChain()),
          _buildMessage(),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildChain() {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(12),
      itemCount: _chain.length,
      itemBuilder: (_, i) {
        final t = _chain[i];
        return Align(
          alignment: t.byPlayer ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: t.byPlayer ? Colors.teal.shade100 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${t.byPlayer ? "あなた" : "CPU"}： ${t.word}',
              style: const TextStyle(fontSize: 18),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: _gameOver ? Colors.amber.shade100 : Colors.transparent,
      child: Text(
        _message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: _gameOver ? Colors.deepOrange : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              enabled: !_gameOver,
              decoration: InputDecoration(
                hintText: _gameOver ? 'ゲーム終了（🔄で再開）' : 'ひらがなで入力',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _gameOver ? null : _submit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            child: const Text('送信'),
          ),
        ],
      ),
    );
  }
}
