/// 個人學習統計（T2.11、FR-22）：只以本機 drift 資料計算（AC-2，訪客無雲端）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_db.dart';
import 'collection.dart';

class LangStats {
  const LangStats({
    required this.lang,
    required this.learnedCount,
    required this.reviewTotal30d,
    required this.reviewCorrect30d,
    required this.pronunciationGrades,
    required this.confusionErrors,
  });

  final String lang;

  /// 已學句數：未刪除的句卡
  final int learnedCount;

  /// 近 30 天測驗數／答對數（回想正確率＝correct/total）
  final int reviewTotal30d;
  final int reviewCorrect30d;

  /// 發音等級分布：great／good／try_again → 次數
  final Map<String, int> pronunciationGrades;

  /// 混淆錯誤次數：答錯且標記 confused_with_lang 的紀錄
  final int confusionErrors;

  double? get recallRate30d =>
      reviewTotal30d == 0 ? null : reviewCorrect30d / reviewTotal30d;
}

class StatsService {
  StatsService(this._db);

  final AppDb _db;

  /// 各目標語言的統計（依學習句數降冪；FR-22.AC-1）
  Future<List<LangStats>> byLanguage() async {
    final now = DateTime.now();
    final since = now.subtract(const Duration(days: 30));
    final cardRows = await _db.select(_db.cards).get();
    // 近 30 天視窗在 Dart 端過濾（個人裝置資料量小）
    final logRows = (await _db.select(_db.reviewLogs).get())
        .where((l) => l.reviewedAt.isAfter(since))
        .toList();

    final langOf = {for (final c in cardRows) c.cardId: c.lang};
    final learned = <String, int>{};
    for (final c in cardRows.where((c) => !c.deleted)) {
      if (c.lang.isEmpty) continue;
      learned[c.lang] = (learned[c.lang] ?? 0) + 1;
    }

    final totals = <String, int>{};
    final corrects = <String, int>{};
    final grades = <String, Map<String, int>>{};
    final confusions = <String, int>{};
    for (final l in logRows) {
      final lang = langOf[l.cardId];
      if (lang == null || lang.isEmpty) continue;
      totals[lang] = (totals[lang] ?? 0) + 1;
      if (l.correct) corrects[lang] = (corrects[lang] ?? 0) + 1;
      final grade = l.pronunciationGrade;
      if (grade != null) {
        final byLang = grades.putIfAbsent(lang, () => {});
        byLang[grade] = (byLang[grade] ?? 0) + 1;
      }
      if (!l.correct && l.confusedWithLang != null) {
        confusions[lang] = (confusions[lang] ?? 0) + 1;
      }
    }

    final langs = learned.keys.toSet()..addAll(totals.keys);
    final stats = [
      for (final lang in langs)
        LangStats(
          lang: lang,
          learnedCount: learned[lang] ?? 0,
          reviewTotal30d: totals[lang] ?? 0,
          reviewCorrect30d: corrects[lang] ?? 0,
          pronunciationGrades: grades[lang] ?? const {},
          confusionErrors: confusions[lang] ?? 0,
        ),
    ]..sort((a, b) => b.learnedCount.compareTo(a.learnedCount));
    return stats;
  }
}

final statsServiceProvider = Provider<StatsService>((ref) {
  return StatsService(ref.watch(appDbProvider));
});
