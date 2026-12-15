/// T2.08：混淆點標記文字（FR-11.AC-1 詞下虛線＋點擊展開說明）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/api/nonlyphony_api.dart';
import 'package:nonlyphony/ui/language_card.dart';

ConfusionHit _hit(int start, int end, [String explanation = 'embarazada 是「懷孕」。']) =>
    ConfusionHit(
      ruleId: 'es-en-false-friend-embarazada',
      type: 'false_friend',
      lang: 'es',
      start: start,
      end: end,
      explanation: explanation,
    );

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('zh'),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  test('utf16SpanOf：code point 索引 → UTF-16（非 BMP 字元在前）', () {
    const text = '🎵embarazada'; // 🎵 = 1 code point、2 UTF-16 units
    expect(utf16SpanOf(text, 1, 11), (2, 12));
    expect(text.substring(2, 12), 'embarazada');
    expect(utf16SpanOf('plain text', 0, 5), (0, 5)); // 全 BMP：兩者相同
    expect(utf16SpanOf('abc', 3, 3), (3, 3)); // 尾端邊界
  });

  testWidgets('命中詞以標記呈現，點擊展開說明（AC-1）', (tester) async {
    await tester.pumpWidget(
      _app(
        ConfusionMarkedText(
          text: 'embarazada',
          hits: [_hit(0, 10)],
          isZh: true,
          accent: Colors.red,
        ),
      ),
    );
    expect(find.byKey(const ValueKey('confusion-marked-text')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confusion-marked-text')));
    await tester.pumpAndSettle();

    expect(find.text('易混淆'), findsOneWidget); // 詞彙表（docs/10）
    expect(find.text('embarazada 是「懷孕」。'), findsOneWidget);
  });

  testWidgets('多個命中：未命中段落維持原樣、標記依序排列', (tester) async {
    await tester.pumpWidget(
      _app(
        ConfusionMarkedText(
          text: 'embarazada y muy embarazada', // 第二次命中起始於 17
          hits: [_hit(0, 10), _hit(17, 27)],
          isZh: true,
          accent: Colors.red,
        ),
      ),
    );
    final rich = tester.widget<Text>(find.byKey(const ValueKey('confusion-marked-text')));
    final span = rich.textSpan! as TextSpan;
    expect(span.toPlainText(), 'embarazada y muy embarazada'); // 未命中文字未被吞掉
    expect(span.children, hasLength(3)); // 命中＋中段＋命中（無前後綴）
  });

  testWidgets('越界或重疊的命中被略過（防禦：不噴例外、不吞字）', (tester) async {
    await tester.pumpWidget(
      _app(
        ConfusionMarkedText(
          text: 'hola',
          hits: [_hit(99, 120), _hit(2, 1)], // 越界、end < start
          isZh: true,
          accent: Colors.red,
        ),
      ),
    );
    final rich = tester.widget<Text>(find.byKey(const ValueKey('confusion-marked-text')));
    expect(rich.textSpan!.toPlainText(), 'hola');
  });
}
