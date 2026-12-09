/// tokens.dart 必須與 docs/design/design-tokens.json 一致（CLAUDE.md §3）。
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:nonlyphony/design/tokens.dart';

void main() {
  final jsonFile =
      File('../../docs/design/design-tokens.json'); // 從 apps/mobile 往上到 repo 根
  final tokens = jsonDecode(jsonFile.readAsStringSync()) as Map<String, dynamic>;

  group('language tokens', () {
    final language = tokens['language'] as Map<String, dynamic>;

    test('六語言 + source 都有定義', () {
      for (final code in [...language.keys.where((k) => k != '_note')]) {
        expect(langStyles, contains(code), reason: 'tokens.dart 缺 $code');
      }
    });

    for (final code in ['en', 'ja', 'ko', 'es', 'fr', 'de', 'source']) {
      test('$code 顏色與徽章一致', () {
        final spec = language[code] as Map<String, dynamic>;
        final style = langStyleOf(code);
        expect(style.badge, spec['badge'] as String);
        expect(_hex(style.light), _norm(spec['light'] as String));
        expect(_hex(style.dark), _norm(spec['dark'] as String));
      });
    }
  });

  group('scalar tokens', () {
    test('font sizes', () {
      final size = tokens['font']['size'] as Map<String, dynamic>;
      expect(FontSizes.caption, size['caption']);
      expect(FontSizes.body, size['body']);
      expect(FontSizes.title, size['title']);
      expect(FontSizes.headline, size['headline']);
    });

    test('spacing', () {
      final space = tokens['space'] as Map<String, dynamic>;
      expect(Spacing.xs, space['xs']);
      expect(Spacing.sm, space['sm']);
      expect(Spacing.md, space['md']);
      expect(Spacing.lg, space['lg']);
      expect(Spacing.xl, space['xl']);
      expect(Spacing.xxl, space['xxl']);
    });

    test('radius', () {
      final radius = tokens['radius'] as Map<String, dynamic>;
      expect(Radii.sm, radius['sm']);
      expect(Radii.md, radius['md']);
      expect(Radii.lg, radius['lg']);
    });

    test('language card metrics', () {
      final card = tokens['languageCard'] as Map<String, dynamic>;
      expect(LanguageCardMetrics.accentBarWidth, card['accentBarWidth']);
      expect(LanguageCardMetrics.padding, card['padding']);
      expect(LanguageCardMetrics.minTouchTarget, card['minTouchTarget']);
    });

    test('motion + grade thresholds', () {
      expect(Motion.harmonyGapMs, tokens['motion']['harmonyGapMs']);
      final grades = tokens['pronunciationGrade'] as Map<String, dynamic>;
      expect(GradeThresholds.greatMin, grades['great']['minScore']);
      expect(GradeThresholds.goodMin, grades['good']['minScore']);
    });
  });
}

String _hex(Color c) => '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
String _norm(String hex) => '#${hex.replaceFirst('#', '').toUpperCase()}';
