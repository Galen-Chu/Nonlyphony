/// 本機資料庫（drift／SQLite）：訪客的句卡與複習紀錄（ADR-007）。
/// 欄位與伺服器端 db/schema.sql 一致；card_id（UUID，裝置產生）為同步鍵。
/// FSRS 排程在 App 端計算（docs/05 §1），階段 1 T1.14 接上。
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_db.g.dart';

/// 句卡（schema.sql card 表）
class Cards extends Table {
  TextColumn get cardId => text()(); // UUID，裝置產生
  TextColumn get variantId => text()();
  RealColumn get stability => real().withDefault(const Constant(0))();
  RealColumn get difficulty => real().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  TextColumn get state => text().withDefault(const Constant('new'))();
  DateTimeColumn get dueAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {cardId};
}

/// 複習紀錄（schema.sql review_log 表；只增不改）
class ReviewLogs extends Table {
  TextColumn get logId => text()(); // UUID
  TextColumn get cardId => text()();
  TextColumn get questionType => text()(); // speak_from_native | listen_choose | cloze
  IntColumn get rating => integer()(); // FSRS 1–4
  BoolColumn get correct => boolean()();
  TextColumn get confusedWithLang => text().nullable()();
  TextColumn get pronunciationGrade => text().nullable()(); // great | good | try_again
  BoolColumn get isDelayedTest => boolean().withDefault(const Constant(false))();
  DateTimeColumn get reviewedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {logId};
}

@DriftDatabase(tables: [Cards, ReviewLogs])
class AppDb extends _$AppDb {
  AppDb(super.e);

  /// 生產環境：app 支援目錄內的 nonlyphony.db
  static Future<AppDb> open() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'nonlyphony.db'));
    return AppDb(NativeDatabase.createInBackground(file));
  }

  @override
  int get schemaVersion => 1;

  /// 到期且未刪除的卡片（FR-18），依到期時間排序
  Future<List<Card>> dueCards({int limit = 100}) =>
      (select(cards)
            ..where((c) => c.deleted.equals(false) & c.dueAt.isSmallerOrEqualValue(DateTime.now()))
            ..orderBy([(c) => OrderingTerm.asc(c.dueAt)])
            ..limit(limit))
          .get();
}
