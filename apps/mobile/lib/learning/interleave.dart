/// 交錯出題（T1.14、FR-18.AC-2；docs/05 §2 原則 P3）。
///
/// 輸入的到期卡片（呼叫端已依 due_at 排序），輸出作答順序：
/// 1. 依 lang 分組，各組依 due_at 排序（最早在前）。
/// 2. 輪轉取卡：選「與上一題不同語言」且「剩餘最多」的組。
/// 3. 候選與上一題同 phrase 時改取該組下一張；都不行才放寬。
/// 4. 只剩一種語言時依序出完。
library;

List<T> interleave<T>(
  Iterable<T> dueCards, {
  required String Function(T) langOf,
  required String Function(T) phraseOf,
}) {
  // 1. 分組（保持輸入的 due_at 順序）
  final groups = <String, List<T>>{};
  for (final c in dueCards) {
    groups.putIfAbsent(langOf(c), () => []).add(c);
  }

  final result = <T>[];
  String? lastLang;
  String? lastPhrase;

  int remaining(String lang) => groups[lang]!.length;

  while (groups.values.any((g) => g.isNotEmpty)) {
    final available = groups.keys.where((l) => remaining(l) > 0).toList();
    // 2. 排除上一題語言（若還有其他選擇）
    var candidates = available.length > 1 && lastLang != null
        ? available.where((l) => l != lastLang).toList()
        : available;
    // 剩餘最多者優先；同量時依最早到期（組順序穩定）
    candidates.sort((a, b) => remaining(b).compareTo(remaining(a)));

    var lang = candidates.first;
    var card = groups[lang]!.first;

    // 3. 與上一題同 phrase → 改取該組下一張；不行則換組；都不行才放寬
    if (groups[lang]!.length > 1 && phraseOf(card) == lastPhrase) {
      card = groups[lang]![1];
    } else if (phraseOf(card) == lastPhrase) {
      final alt = candidates
          .skip(1)
          .where((l) => phraseOf(groups[l]!.first) != lastPhrase)
          .firstOrNull;
      if (alt != null) {
        lang = alt;
        card = groups[lang]!.first;
      }
    }

    groups[lang]!.remove(card);
    result.add(card);
    lastLang = lang;
    lastPhrase = phraseOf(card);
  }
  return result;
}
