/// 複習作答階段（T1.15、FR-19）：三種題型、評分對應、confused_with_lang。
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_db.dart';
import '../learning/fsrs.dart';
import '../state/review.dart';

enum QuestionType { speakFromNative, listenChoose, cloze }

/// 自評（FR-19.AC-1）：忘記／模糊／記得
enum SelfAssessment { forgot, fuzzy, remembered }

/// docs/05 §1 評分對應：忘記→1；模糊或發音 try_again→2；good→3；great＋記得→4
int ratingOf(SelfAssessment self, {String? pronunciationGrade}) {
  switch (self) {
    case SelfAssessment.forgot:
      return kRatingAgain;
    case SelfAssessment.fuzzy:
      return kRatingHard;
    case SelfAssessment.remembered:
      if (pronunciationGrade == 'great') return kRatingEasy;
      if (pronunciationGrade == 'try_again') return kRatingHard;
      return kRatingGood;
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.type,
    required this.card,
    this.options = const [],
    this.answerIndex = 0,
    this.blankWord = '',
  });

  final QuestionType type;
  final Card card;

  /// 聽音選句：4 個選項（answerIndex 為正確）
  final List<String> options;
  final int answerIndex;

  /// 填空：被挖空的詞
  final String blankWord;
}

class ReviewSessionController extends Notifier<List<QuizQuestion>> {
  @override
  List<QuizQuestion> build() => [];

  ReviewEngine get _engine => ref.read(reviewEngineProvider);

  int _index = 0;
  int get index => _index;

  /// T1.18：延遲測驗模式（FR-19.AC-5：一律「看母語說目標語」、is_delayed_test）
  bool _delayed = false;

  /// FR-19.AC-2/AC-3：從到期卡片建立題目（依序輪替題型）
  Future<void> load() async {
    _delayed = false;
    final queue = await _engine.todayQueue();
    final questions = <QuizQuestion>[];
    for (final (i, card) in queue.indexed) {
      final type = QuestionType.values[i % QuestionType.values.length];
      if (type == QuestionType.listenChoose) {
        final distractors = await _engine.distractors(correct: card);
        final options = [
          card.variantText,
          ...distractors.map((d) => d.variantText),
        ]..shuffle(Random(card.cardId.hashCode));
        questions.add(QuizQuestion(
          type: type,
          card: card,
          options: options,
          answerIndex: options.indexOf(card.variantText),
        ));
      } else if (type == QuestionType.cloze) {
        questions.add(QuizQuestion(
          type: type,
          card: card,
          blankWord: _keywordOf(card.variantText),
        ));
      } else {
        questions.add(QuizQuestion(type: type, card: card));
      }
    }
    _index = 0;
    state = questions;
  }

  /// 挖空關鍵詞：最長的詞（無空白分詞的 CJK 取中段 2–4 字）
  String _keywordOf(String text) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.length >= 2) {
      return words.reduce((a, b) => a.length >= b.length ? a : b);
    }
    final t = words.isEmpty ? text : words.first;
    final len = t.length <= 4 ? t.length : (t.length >= 8 ? 4 : 2);
    final start = (t.length - len) ~/ 2;
    return t.substring(start, start + len);
  }

  bool get hasNext => _index < state.length;

  QuizQuestion? get current => hasNext ? state[_index] : null;

  /// 聽音選句作答：AC-4 答錯且選項屬於其他語言 → confused_with_lang
  Future<void> answerListen(QuizQuestion q, String chosenText) async {
    final correctText = q.card.variantText;
    final isCorrect = chosenText == correctText;
    String? confused;
    if (!isCorrect) {
      confused = await _engine.langOfText(chosenText, exclude: q.card.lang);
    }
    await _finish(
      q,
      rating: isCorrect ? kRatingGood : kRatingAgain,
      correct: isCorrect,
      confusedWithLang: confused,
    );
  }

  /// 填空作答（大小寫與首尾空白不計）
  Future<void> answerCloze(QuizQuestion q, String answer) async {
    final norm = (String s) => s.trim().toLowerCase();
    final isCorrect = norm(answer) == norm(q.blankWord);
    await _finish(
      q,
      rating: isCorrect ? kRatingGood : kRatingAgain,
      correct: isCorrect,
    );
  }

  /// 看母語說目標語：評分等級＋自評（FR-19.AC-1）
  Future<void> answerSpeak(
    QuizQuestion q, {
    required SelfAssessment self,
    String? pronunciationGrade,
  }) async {
    await _finish(
      q,
      rating: ratingOf(self, pronunciationGrade: pronunciationGrade),
      correct: self != SelfAssessment.forgot,
      pronunciationGrade: pronunciationGrade,
    );
  }

  Future<void> _finish(
    QuizQuestion q, {
    required int rating,
    required bool correct,
    String? confusedWithLang,
    String? pronunciationGrade,
  }) async {
    await _engine.grade(q.card.cardId, rating);
    await _engine.logReview(
      cardId: q.card.cardId,
      questionType: switch (q.type) {
        QuestionType.speakFromNative => 'speak_from_native',
        QuestionType.listenChoose => 'listen_choose',
        QuestionType.cloze => 'cloze',
      },
      rating: rating,
      correct: correct,
      confusedWithLang: confusedWithLang,
      pronunciationGrade: pronunciationGrade,
      isDelayedTest: _delayed,
    );
  }

  /// 使用者按「下一題」才前進（答題回饋顯示於原題）
  void next() {
    if (!hasNext) return;
    _index++;
    state = [...state];
  }

  /// T1.18：延遲測驗——學習過的句子、全部看母語說目標語（FR-19.AC-5）
  Future<void> loadDelayed() async {
    _delayed = true;
    final cards = await _engine.learnedCards();
    _index = 0;
    state = [for (final card in cards) QuizQuestion(type: QuestionType.speakFromNative, card: card)];
  }
}

final reviewSessionProvider =
    NotifierProvider<ReviewSessionController, List<QuizQuestion>>(
  ReviewSessionController.new,
);
