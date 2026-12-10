/// T1.14：交錯出題順序（FR-18.AC-2；docs/05 §2）。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/learning/interleave.dart';

class _C {
  const _C(this.id, this.lang, this.phrase);
  final String id;
  final String lang;
  final String phrase;

  @override
  String toString() => id;
}

void main() {
  test('相鄰兩題不同語言（FR-18.AC-2）', () {
    final due = [
      const _C('ja1', 'ja', 'p1'),
      const _C('ja2', 'ja', 'p2'),
      const _C('ja3', 'ja', 'p3'),
      const _C('es1', 'es', 'p4'),
      const _C('es2', 'es', 'p5'),
      const _C('en1', 'en', 'p6'),
    ];
    final order = interleave(due, langOf: (c) => c.lang, phraseOf: (c) => c.phrase);
    expect(order.length, due.length);
    for (var i = 1; i < order.length; i++) {
      expect(order[i].lang == order[i - 1].lang, isFalse,
          reason: '第 $i 題與上一題同語言：$order');
    }
  });

  test('同一 phrase 的卡不連續（可行時：改取該組下一張）', () {
    final due = [
      const _C('ja1', 'ja', 'p1'),
      const _C('en1', 'en', 'p1'), // 同 phrase
      const _C('en2', 'en', 'p3'),
      const _C('ja2', 'ja', 'p2'),
    ];
    final order = interleave(due, langOf: (c) => c.lang, phraseOf: (c) => c.phrase);
    expect(order.length, 4);
    for (var i = 1; i < order.length; i++) {
      expect(order[i].phrase == order[i - 1].phrase, isFalse,
          reason: '同 phrase 連續出現：$order');
    }
  });

  test('同 phrase 無法避免時才放寬（語言仍交替）', () {
    final due = [
      const _C('ja1', 'ja', 'p1'),
      const _C('en1', 'en', 'p1'), // 同 phrase 且 en 組僅此一張
      const _C('ja2', 'ja', 'p2'),
    ];
    final order = interleave(due, langOf: (c) => c.lang, phraseOf: (c) => c.phrase);
    expect(order.map((c) => c.id).toList(), ['ja1', 'en1', 'ja2']);
    for (var i = 1; i < order.length; i++) {
      expect(order[i].lang == order[i - 1].lang, isFalse);
    }
  });

  test('只剩單一語言時依序出完', () {
    final due = [
      const _C('ja1', 'ja', 'p1'),
      const _C('ja2', 'ja', 'p2'),
      const _C('ja3', 'ja', 'p3'),
    ];
    final order = interleave(due, langOf: (c) => c.lang, phraseOf: (c) => c.phrase);
    expect(order.map((c) => c.id).toList(), ['ja1', 'ja2', 'ja3']);
  });

  test('各組內依 due_at（輸入順序）取卡', () {
    final due = [
      const _C('ja-早', 'ja', 'p1'),
      const _C('ja-晚', 'ja', 'p2'),
      const _C('es1', 'es', 'p3'),
      const _C('es2', 'es', 'p4'),
    ];
    final order = interleave(due, langOf: (c) => c.lang, phraseOf: (c) => c.phrase);
    final jaIdx = order.indexWhere((c) => c.id == 'ja-早');
    final jaLate = order.indexWhere((c) => c.id == 'ja-晚');
    expect(jaIdx, lessThan(jaLate));
  });

  test('兩組交替：剩餘最多者先出', () {
    final due = [
      const _C('ja1', 'ja', 'p1'),
      const _C('ja2', 'ja', 'p2'),
      const _C('es1', 'es', 'p3'),
    ];
    final order = interleave(due, langOf: (c) => c.lang, phraseOf: (c) => c.phrase);
    expect(order.map((c) => c.lang).toList(), ['ja', 'es', 'ja']);
  });
}
