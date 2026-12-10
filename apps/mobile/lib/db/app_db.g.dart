// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_db.dart';

// ignore_for_file: type=lint
class $CardsTable extends Cards with TableInfo<$CardsTable, Card> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  @override
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
    'lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceTextMeta = const VerificationMeta(
    'sourceText',
  );
  @override
  late final GeneratedColumn<String> sourceText = GeneratedColumn<String>(
    'source_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _variantTextMeta = const VerificationMeta(
    'variantText',
  );
  @override
  late final GeneratedColumn<String> variantText = GeneratedColumn<String>(
    'variant_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _romanizationMeta = const VerificationMeta(
    'romanization',
  );
  @override
  late final GeneratedColumn<String> romanization = GeneratedColumn<String>(
    'romanization',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phraseIdMeta = const VerificationMeta(
    'phraseId',
  );
  @override
  late final GeneratedColumn<String> phraseId = GeneratedColumn<String>(
    'phrase_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('new'),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    variantId,
    lang,
    sourceText,
    variantText,
    romanization,
    phraseId,
    stability,
    difficulty,
    reps,
    lapses,
    state,
    dueAt,
    deleted,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Card> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('lang')) {
      context.handle(
        _langMeta,
        lang.isAcceptableOrUnknown(data['lang']!, _langMeta),
      );
    }
    if (data.containsKey('source_text')) {
      context.handle(
        _sourceTextMeta,
        sourceText.isAcceptableOrUnknown(data['source_text']!, _sourceTextMeta),
      );
    }
    if (data.containsKey('variant_text')) {
      context.handle(
        _variantTextMeta,
        variantText.isAcceptableOrUnknown(
          data['variant_text']!,
          _variantTextMeta,
        ),
      );
    }
    if (data.containsKey('romanization')) {
      context.handle(
        _romanizationMeta,
        romanization.isAcceptableOrUnknown(
          data['romanization']!,
          _romanizationMeta,
        ),
      );
    }
    if (data.containsKey('phrase_id')) {
      context.handle(
        _phraseIdMeta,
        phraseId.isAcceptableOrUnknown(data['phrase_id']!, _phraseIdMeta),
      );
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId};
  @override
  Card map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Card(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      lang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang'],
      )!,
      sourceText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_text'],
      )!,
      variantText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_text'],
      )!,
      romanization: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romanization'],
      ),
      phraseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phrase_id'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class Card extends DataClass implements Insertable<Card> {
  final String cardId;
  final String variantId;
  final String lang;
  final String sourceText;
  final String variantText;
  final String? romanization;
  final String phraseId;
  final double stability;
  final double difficulty;
  final int reps;
  final int lapses;
  final String state;
  final DateTime dueAt;
  final bool deleted;
  final DateTime updatedAt;
  const Card({
    required this.cardId,
    required this.variantId,
    required this.lang,
    required this.sourceText,
    required this.variantText,
    this.romanization,
    required this.phraseId,
    required this.stability,
    required this.difficulty,
    required this.reps,
    required this.lapses,
    required this.state,
    required this.dueAt,
    required this.deleted,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['variant_id'] = Variable<String>(variantId);
    map['lang'] = Variable<String>(lang);
    map['source_text'] = Variable<String>(sourceText);
    map['variant_text'] = Variable<String>(variantText);
    if (!nullToAbsent || romanization != null) {
      map['romanization'] = Variable<String>(romanization);
    }
    map['phrase_id'] = Variable<String>(phraseId);
    map['stability'] = Variable<double>(stability);
    map['difficulty'] = Variable<double>(difficulty);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    map['state'] = Variable<String>(state);
    map['due_at'] = Variable<DateTime>(dueAt);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      cardId: Value(cardId),
      variantId: Value(variantId),
      lang: Value(lang),
      sourceText: Value(sourceText),
      variantText: Value(variantText),
      romanization: romanization == null && nullToAbsent
          ? const Value.absent()
          : Value(romanization),
      phraseId: Value(phraseId),
      stability: Value(stability),
      difficulty: Value(difficulty),
      reps: Value(reps),
      lapses: Value(lapses),
      state: Value(state),
      dueAt: Value(dueAt),
      deleted: Value(deleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory Card.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Card(
      cardId: serializer.fromJson<String>(json['cardId']),
      variantId: serializer.fromJson<String>(json['variantId']),
      lang: serializer.fromJson<String>(json['lang']),
      sourceText: serializer.fromJson<String>(json['sourceText']),
      variantText: serializer.fromJson<String>(json['variantText']),
      romanization: serializer.fromJson<String?>(json['romanization']),
      phraseId: serializer.fromJson<String>(json['phraseId']),
      stability: serializer.fromJson<double>(json['stability']),
      difficulty: serializer.fromJson<double>(json['difficulty']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      state: serializer.fromJson<String>(json['state']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'variantId': serializer.toJson<String>(variantId),
      'lang': serializer.toJson<String>(lang),
      'sourceText': serializer.toJson<String>(sourceText),
      'variantText': serializer.toJson<String>(variantText),
      'romanization': serializer.toJson<String?>(romanization),
      'phraseId': serializer.toJson<String>(phraseId),
      'stability': serializer.toJson<double>(stability),
      'difficulty': serializer.toJson<double>(difficulty),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'state': serializer.toJson<String>(state),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'deleted': serializer.toJson<bool>(deleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Card copyWith({
    String? cardId,
    String? variantId,
    String? lang,
    String? sourceText,
    String? variantText,
    Value<String?> romanization = const Value.absent(),
    String? phraseId,
    double? stability,
    double? difficulty,
    int? reps,
    int? lapses,
    String? state,
    DateTime? dueAt,
    bool? deleted,
    DateTime? updatedAt,
  }) => Card(
    cardId: cardId ?? this.cardId,
    variantId: variantId ?? this.variantId,
    lang: lang ?? this.lang,
    sourceText: sourceText ?? this.sourceText,
    variantText: variantText ?? this.variantText,
    romanization: romanization.present ? romanization.value : this.romanization,
    phraseId: phraseId ?? this.phraseId,
    stability: stability ?? this.stability,
    difficulty: difficulty ?? this.difficulty,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    state: state ?? this.state,
    dueAt: dueAt ?? this.dueAt,
    deleted: deleted ?? this.deleted,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Card copyWithCompanion(CardsCompanion data) {
    return Card(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      lang: data.lang.present ? data.lang.value : this.lang,
      sourceText: data.sourceText.present
          ? data.sourceText.value
          : this.sourceText,
      variantText: data.variantText.present
          ? data.variantText.value
          : this.variantText,
      romanization: data.romanization.present
          ? data.romanization.value
          : this.romanization,
      phraseId: data.phraseId.present ? data.phraseId.value : this.phraseId,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      state: data.state.present ? data.state.value : this.state,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Card(')
          ..write('cardId: $cardId, ')
          ..write('variantId: $variantId, ')
          ..write('lang: $lang, ')
          ..write('sourceText: $sourceText, ')
          ..write('variantText: $variantText, ')
          ..write('romanization: $romanization, ')
          ..write('phraseId: $phraseId, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cardId,
    variantId,
    lang,
    sourceText,
    variantText,
    romanization,
    phraseId,
    stability,
    difficulty,
    reps,
    lapses,
    state,
    dueAt,
    deleted,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Card &&
          other.cardId == this.cardId &&
          other.variantId == this.variantId &&
          other.lang == this.lang &&
          other.sourceText == this.sourceText &&
          other.variantText == this.variantText &&
          other.romanization == this.romanization &&
          other.phraseId == this.phraseId &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.state == this.state &&
          other.dueAt == this.dueAt &&
          other.deleted == this.deleted &&
          other.updatedAt == this.updatedAt);
}

class CardsCompanion extends UpdateCompanion<Card> {
  final Value<String> cardId;
  final Value<String> variantId;
  final Value<String> lang;
  final Value<String> sourceText;
  final Value<String> variantText;
  final Value<String?> romanization;
  final Value<String> phraseId;
  final Value<double> stability;
  final Value<double> difficulty;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<String> state;
  final Value<DateTime> dueAt;
  final Value<bool> deleted;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CardsCompanion({
    this.cardId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.lang = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.variantText = const Value.absent(),
    this.romanization = const Value.absent(),
    this.phraseId = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.state = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String cardId,
    required String variantId,
    this.lang = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.variantText = const Value.absent(),
    this.romanization = const Value.absent(),
    this.phraseId = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.state = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       variantId = Value(variantId);
  static Insertable<Card> custom({
    Expression<String>? cardId,
    Expression<String>? variantId,
    Expression<String>? lang,
    Expression<String>? sourceText,
    Expression<String>? variantText,
    Expression<String>? romanization,
    Expression<String>? phraseId,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<String>? state,
    Expression<DateTime>? dueAt,
    Expression<bool>? deleted,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (variantId != null) 'variant_id': variantId,
      if (lang != null) 'lang': lang,
      if (sourceText != null) 'source_text': sourceText,
      if (variantText != null) 'variant_text': variantText,
      if (romanization != null) 'romanization': romanization,
      if (phraseId != null) 'phrase_id': phraseId,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (state != null) 'state': state,
      if (dueAt != null) 'due_at': dueAt,
      if (deleted != null) 'deleted': deleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? cardId,
    Value<String>? variantId,
    Value<String>? lang,
    Value<String>? sourceText,
    Value<String>? variantText,
    Value<String?>? romanization,
    Value<String>? phraseId,
    Value<double>? stability,
    Value<double>? difficulty,
    Value<int>? reps,
    Value<int>? lapses,
    Value<String>? state,
    Value<DateTime>? dueAt,
    Value<bool>? deleted,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      cardId: cardId ?? this.cardId,
      variantId: variantId ?? this.variantId,
      lang: lang ?? this.lang,
      sourceText: sourceText ?? this.sourceText,
      variantText: variantText ?? this.variantText,
      romanization: romanization ?? this.romanization,
      phraseId: phraseId ?? this.phraseId,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      state: state ?? this.state,
      dueAt: dueAt ?? this.dueAt,
      deleted: deleted ?? this.deleted,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (sourceText.present) {
      map['source_text'] = Variable<String>(sourceText.value);
    }
    if (variantText.present) {
      map['variant_text'] = Variable<String>(variantText.value);
    }
    if (romanization.present) {
      map['romanization'] = Variable<String>(romanization.value);
    }
    if (phraseId.present) {
      map['phrase_id'] = Variable<String>(phraseId.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('cardId: $cardId, ')
          ..write('variantId: $variantId, ')
          ..write('lang: $lang, ')
          ..write('sourceText: $sourceText, ')
          ..write('variantText: $variantText, ')
          ..write('romanization: $romanization, ')
          ..write('phraseId: $phraseId, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _logIdMeta = const VerificationMeta('logId');
  @override
  late final GeneratedColumn<String> logId = GeneratedColumn<String>(
    'log_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionTypeMeta = const VerificationMeta(
    'questionType',
  );
  @override
  late final GeneratedColumn<String> questionType = GeneratedColumn<String>(
    'question_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _confusedWithLangMeta = const VerificationMeta(
    'confusedWithLang',
  );
  @override
  late final GeneratedColumn<String> confusedWithLang = GeneratedColumn<String>(
    'confused_with_lang',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pronunciationGradeMeta =
      const VerificationMeta('pronunciationGrade');
  @override
  late final GeneratedColumn<String> pronunciationGrade =
      GeneratedColumn<String>(
        'pronunciation_grade',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isDelayedTestMeta = const VerificationMeta(
    'isDelayedTest',
  );
  @override
  late final GeneratedColumn<bool> isDelayedTest = GeneratedColumn<bool>(
    'is_delayed_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_delayed_test" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    logId,
    cardId,
    questionType,
    rating,
    correct,
    confusedWithLang,
    pronunciationGrade,
    isDelayedTest,
    reviewedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('log_id')) {
      context.handle(
        _logIdMeta,
        logId.isAcceptableOrUnknown(data['log_id']!, _logIdMeta),
      );
    } else if (isInserting) {
      context.missing(_logIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('question_type')) {
      context.handle(
        _questionTypeMeta,
        questionType.isAcceptableOrUnknown(
          data['question_type']!,
          _questionTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionTypeMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('confused_with_lang')) {
      context.handle(
        _confusedWithLangMeta,
        confusedWithLang.isAcceptableOrUnknown(
          data['confused_with_lang']!,
          _confusedWithLangMeta,
        ),
      );
    }
    if (data.containsKey('pronunciation_grade')) {
      context.handle(
        _pronunciationGradeMeta,
        pronunciationGrade.isAcceptableOrUnknown(
          data['pronunciation_grade']!,
          _pronunciationGradeMeta,
        ),
      );
    }
    if (data.containsKey('is_delayed_test')) {
      context.handle(
        _isDelayedTestMeta,
        isDelayedTest.isAcceptableOrUnknown(
          data['is_delayed_test']!,
          _isDelayedTestMeta,
        ),
      );
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {logId};
  @override
  ReviewLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLog(
      logId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      questionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_type'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      confusedWithLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confused_with_lang'],
      ),
      pronunciationGrade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pronunciation_grade'],
      ),
      isDelayedTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_delayed_test'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }
}

class ReviewLog extends DataClass implements Insertable<ReviewLog> {
  final String logId;
  final String cardId;
  final String questionType;
  final int rating;
  final bool correct;
  final String? confusedWithLang;
  final String? pronunciationGrade;
  final bool isDelayedTest;
  final DateTime reviewedAt;
  const ReviewLog({
    required this.logId,
    required this.cardId,
    required this.questionType,
    required this.rating,
    required this.correct,
    this.confusedWithLang,
    this.pronunciationGrade,
    required this.isDelayedTest,
    required this.reviewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['log_id'] = Variable<String>(logId);
    map['card_id'] = Variable<String>(cardId);
    map['question_type'] = Variable<String>(questionType);
    map['rating'] = Variable<int>(rating);
    map['correct'] = Variable<bool>(correct);
    if (!nullToAbsent || confusedWithLang != null) {
      map['confused_with_lang'] = Variable<String>(confusedWithLang);
    }
    if (!nullToAbsent || pronunciationGrade != null) {
      map['pronunciation_grade'] = Variable<String>(pronunciationGrade);
    }
    map['is_delayed_test'] = Variable<bool>(isDelayedTest);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      logId: Value(logId),
      cardId: Value(cardId),
      questionType: Value(questionType),
      rating: Value(rating),
      correct: Value(correct),
      confusedWithLang: confusedWithLang == null && nullToAbsent
          ? const Value.absent()
          : Value(confusedWithLang),
      pronunciationGrade: pronunciationGrade == null && nullToAbsent
          ? const Value.absent()
          : Value(pronunciationGrade),
      isDelayedTest: Value(isDelayedTest),
      reviewedAt: Value(reviewedAt),
    );
  }

  factory ReviewLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLog(
      logId: serializer.fromJson<String>(json['logId']),
      cardId: serializer.fromJson<String>(json['cardId']),
      questionType: serializer.fromJson<String>(json['questionType']),
      rating: serializer.fromJson<int>(json['rating']),
      correct: serializer.fromJson<bool>(json['correct']),
      confusedWithLang: serializer.fromJson<String?>(json['confusedWithLang']),
      pronunciationGrade: serializer.fromJson<String?>(
        json['pronunciationGrade'],
      ),
      isDelayedTest: serializer.fromJson<bool>(json['isDelayedTest']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'logId': serializer.toJson<String>(logId),
      'cardId': serializer.toJson<String>(cardId),
      'questionType': serializer.toJson<String>(questionType),
      'rating': serializer.toJson<int>(rating),
      'correct': serializer.toJson<bool>(correct),
      'confusedWithLang': serializer.toJson<String?>(confusedWithLang),
      'pronunciationGrade': serializer.toJson<String?>(pronunciationGrade),
      'isDelayedTest': serializer.toJson<bool>(isDelayedTest),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
    };
  }

  ReviewLog copyWith({
    String? logId,
    String? cardId,
    String? questionType,
    int? rating,
    bool? correct,
    Value<String?> confusedWithLang = const Value.absent(),
    Value<String?> pronunciationGrade = const Value.absent(),
    bool? isDelayedTest,
    DateTime? reviewedAt,
  }) => ReviewLog(
    logId: logId ?? this.logId,
    cardId: cardId ?? this.cardId,
    questionType: questionType ?? this.questionType,
    rating: rating ?? this.rating,
    correct: correct ?? this.correct,
    confusedWithLang: confusedWithLang.present
        ? confusedWithLang.value
        : this.confusedWithLang,
    pronunciationGrade: pronunciationGrade.present
        ? pronunciationGrade.value
        : this.pronunciationGrade,
    isDelayedTest: isDelayedTest ?? this.isDelayedTest,
    reviewedAt: reviewedAt ?? this.reviewedAt,
  );
  ReviewLog copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLog(
      logId: data.logId.present ? data.logId.value : this.logId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      questionType: data.questionType.present
          ? data.questionType.value
          : this.questionType,
      rating: data.rating.present ? data.rating.value : this.rating,
      correct: data.correct.present ? data.correct.value : this.correct,
      confusedWithLang: data.confusedWithLang.present
          ? data.confusedWithLang.value
          : this.confusedWithLang,
      pronunciationGrade: data.pronunciationGrade.present
          ? data.pronunciationGrade.value
          : this.pronunciationGrade,
      isDelayedTest: data.isDelayedTest.present
          ? data.isDelayedTest.value
          : this.isDelayedTest,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLog(')
          ..write('logId: $logId, ')
          ..write('cardId: $cardId, ')
          ..write('questionType: $questionType, ')
          ..write('rating: $rating, ')
          ..write('correct: $correct, ')
          ..write('confusedWithLang: $confusedWithLang, ')
          ..write('pronunciationGrade: $pronunciationGrade, ')
          ..write('isDelayedTest: $isDelayedTest, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    logId,
    cardId,
    questionType,
    rating,
    correct,
    confusedWithLang,
    pronunciationGrade,
    isDelayedTest,
    reviewedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLog &&
          other.logId == this.logId &&
          other.cardId == this.cardId &&
          other.questionType == this.questionType &&
          other.rating == this.rating &&
          other.correct == this.correct &&
          other.confusedWithLang == this.confusedWithLang &&
          other.pronunciationGrade == this.pronunciationGrade &&
          other.isDelayedTest == this.isDelayedTest &&
          other.reviewedAt == this.reviewedAt);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLog> {
  final Value<String> logId;
  final Value<String> cardId;
  final Value<String> questionType;
  final Value<int> rating;
  final Value<bool> correct;
  final Value<String?> confusedWithLang;
  final Value<String?> pronunciationGrade;
  final Value<bool> isDelayedTest;
  final Value<DateTime> reviewedAt;
  final Value<int> rowid;
  const ReviewLogsCompanion({
    this.logId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.questionType = const Value.absent(),
    this.rating = const Value.absent(),
    this.correct = const Value.absent(),
    this.confusedWithLang = const Value.absent(),
    this.pronunciationGrade = const Value.absent(),
    this.isDelayedTest = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    required String logId,
    required String cardId,
    required String questionType,
    required int rating,
    required bool correct,
    this.confusedWithLang = const Value.absent(),
    this.pronunciationGrade = const Value.absent(),
    this.isDelayedTest = const Value.absent(),
    required DateTime reviewedAt,
    this.rowid = const Value.absent(),
  }) : logId = Value(logId),
       cardId = Value(cardId),
       questionType = Value(questionType),
       rating = Value(rating),
       correct = Value(correct),
       reviewedAt = Value(reviewedAt);
  static Insertable<ReviewLog> custom({
    Expression<String>? logId,
    Expression<String>? cardId,
    Expression<String>? questionType,
    Expression<int>? rating,
    Expression<bool>? correct,
    Expression<String>? confusedWithLang,
    Expression<String>? pronunciationGrade,
    Expression<bool>? isDelayedTest,
    Expression<DateTime>? reviewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (logId != null) 'log_id': logId,
      if (cardId != null) 'card_id': cardId,
      if (questionType != null) 'question_type': questionType,
      if (rating != null) 'rating': rating,
      if (correct != null) 'correct': correct,
      if (confusedWithLang != null) 'confused_with_lang': confusedWithLang,
      if (pronunciationGrade != null) 'pronunciation_grade': pronunciationGrade,
      if (isDelayedTest != null) 'is_delayed_test': isDelayedTest,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<String>? logId,
    Value<String>? cardId,
    Value<String>? questionType,
    Value<int>? rating,
    Value<bool>? correct,
    Value<String?>? confusedWithLang,
    Value<String?>? pronunciationGrade,
    Value<bool>? isDelayedTest,
    Value<DateTime>? reviewedAt,
    Value<int>? rowid,
  }) {
    return ReviewLogsCompanion(
      logId: logId ?? this.logId,
      cardId: cardId ?? this.cardId,
      questionType: questionType ?? this.questionType,
      rating: rating ?? this.rating,
      correct: correct ?? this.correct,
      confusedWithLang: confusedWithLang ?? this.confusedWithLang,
      pronunciationGrade: pronunciationGrade ?? this.pronunciationGrade,
      isDelayedTest: isDelayedTest ?? this.isDelayedTest,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (logId.present) {
      map['log_id'] = Variable<String>(logId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (questionType.present) {
      map['question_type'] = Variable<String>(questionType.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (confusedWithLang.present) {
      map['confused_with_lang'] = Variable<String>(confusedWithLang.value);
    }
    if (pronunciationGrade.present) {
      map['pronunciation_grade'] = Variable<String>(pronunciationGrade.value);
    }
    if (isDelayedTest.present) {
      map['is_delayed_test'] = Variable<bool>(isDelayedTest.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('logId: $logId, ')
          ..write('cardId: $cardId, ')
          ..write('questionType: $questionType, ')
          ..write('rating: $rating, ')
          ..write('correct: $correct, ')
          ..write('confusedWithLang: $confusedWithLang, ')
          ..write('pronunciationGrade: $pronunciationGrade, ')
          ..write('isDelayedTest: $isDelayedTest, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cards, reviewLogs];
}

typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  required String cardId,
  required String variantId,
  Value<String> lang,
  Value<String> sourceText,
  Value<String> variantText,
  Value<String?> romanization,
  Value<String> phraseId,
  Value<double> stability,
  Value<double> difficulty,
  Value<int> reps,
  Value<int> lapses,
  Value<String> state,
  Value<DateTime> dueAt,
  Value<bool> deleted,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<String> cardId,
  Value<String> variantId,
  Value<String> lang,
  Value<String> sourceText,
  Value<String> variantText,
  Value<String?> romanization,
  Value<String> phraseId,
  Value<double> stability,
  Value<double> difficulty,
  Value<int> reps,
  Value<int> lapses,
  Value<String> state,
  Value<DateTime> dueAt,
  Value<bool> deleted,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$CardsTableFilterComposer extends Composer<_$AppDb, $CardsTable> {
  $$CardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantText => $composableBuilder(
    column: $table.variantText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get romanization => $composableBuilder(
    column: $table.romanization,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardsTableOrderingComposer extends Composer<_$AppDb, $CardsTable> {
  $$CardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantText => $composableBuilder(
    column: $table.variantText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get romanization => $composableBuilder(
    column: $table.romanization,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardsTableAnnotationComposer extends Composer<_$AppDb, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantText => $composableBuilder(
    column: $table.variantText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get romanization => $composableBuilder(
    column: $table.romanization,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phraseId =>
      $composableBuilder(column: $table.phraseId, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CardsTable,
          Card,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (Card, BaseReferences<_$AppDb, $CardsTable, Card>),
          Card,
          PrefetchHooks Function()
        > {
  $$CardsTableTableManager(_$AppDb db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cardId = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<String> lang = const Value.absent(),
                Value<String> sourceText = const Value.absent(),
                Value<String> variantText = const Value.absent(),
                Value<String?> romanization = const Value.absent(),
                Value<String> phraseId = const Value.absent(),
                Value<double> stability = const Value.absent(),
                Value<double> difficulty = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                cardId: cardId,
                variantId: variantId,
                lang: lang,
                sourceText: sourceText,
                variantText: variantText,
                romanization: romanization,
                phraseId: phraseId,
                stability: stability,
                difficulty: difficulty,
                reps: reps,
                lapses: lapses,
                state: state,
                dueAt: dueAt,
                deleted: deleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cardId,
                required String variantId,
                Value<String> lang = const Value.absent(),
                Value<String> sourceText = const Value.absent(),
                Value<String> variantText = const Value.absent(),
                Value<String?> romanization = const Value.absent(),
                Value<String> phraseId = const Value.absent(),
                Value<double> stability = const Value.absent(),
                Value<double> difficulty = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                cardId: cardId,
                variantId: variantId,
                lang: lang,
                sourceText: sourceText,
                variantText: variantText,
                romanization: romanization,
                phraseId: phraseId,
                stability: stability,
                difficulty: difficulty,
                reps: reps,
                lapses: lapses,
                state: state,
                dueAt: dueAt,
                deleted: deleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, Card>(table),
                  BaseReferences<_$AppDb, $CardsTable, Card>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CardsTable,
      Card,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (Card, BaseReferences<_$AppDb, $CardsTable, Card>),
      Card,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  required String logId,
  required String cardId,
  required String questionType,
  required int rating,
  required bool correct,
  Value<String?> confusedWithLang,
  Value<String?> pronunciationGrade,
  Value<bool> isDelayedTest,
  required DateTime reviewedAt,
  Value<int> rowid,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<String> logId,
  Value<String> cardId,
  Value<String> questionType,
  Value<int> rating,
  Value<bool> correct,
  Value<String?> confusedWithLang,
  Value<String?> pronunciationGrade,
  Value<bool> isDelayedTest,
  Value<DateTime> reviewedAt,
  Value<int> rowid,
});

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDb, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get logId => $composableBuilder(
    column: $table.logId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confusedWithLang => $composableBuilder(
    column: $table.confusedWithLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pronunciationGrade => $composableBuilder(
    column: $table.pronunciationGrade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDelayedTest => $composableBuilder(
    column: $table.isDelayedTest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDb, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get logId => $composableBuilder(
    column: $table.logId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confusedWithLang => $composableBuilder(
    column: $table.confusedWithLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pronunciationGrade => $composableBuilder(
    column: $table.pronunciationGrade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDelayedTest => $composableBuilder(
    column: $table.isDelayedTest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDb, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get logId =>
      $composableBuilder(column: $table.logId, builder: (column) => column);

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<String> get confusedWithLang => $composableBuilder(
    column: $table.confusedWithLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pronunciationGrade => $composableBuilder(
    column: $table.pronunciationGrade,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDelayedTest => $composableBuilder(
    column: $table.isDelayedTest,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ReviewLogsTable,
          ReviewLog,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (ReviewLog, BaseReferences<_$AppDb, $ReviewLogsTable, ReviewLog>),
          ReviewLog,
          PrefetchHooks Function()
        > {
  $$ReviewLogsTableTableManager(_$AppDb db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> logId = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<String> questionType = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<String?> confusedWithLang = const Value.absent(),
                Value<String?> pronunciationGrade = const Value.absent(),
                Value<bool> isDelayedTest = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion(
                logId: logId,
                cardId: cardId,
                questionType: questionType,
                rating: rating,
                correct: correct,
                confusedWithLang: confusedWithLang,
                pronunciationGrade: pronunciationGrade,
                isDelayedTest: isDelayedTest,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String logId,
                required String cardId,
                required String questionType,
                required int rating,
                required bool correct,
                Value<String?> confusedWithLang = const Value.absent(),
                Value<String?> pronunciationGrade = const Value.absent(),
                Value<bool> isDelayedTest = const Value.absent(),
                required DateTime reviewedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                logId: logId,
                cardId: cardId,
                questionType: questionType,
                rating: rating,
                correct: correct,
                confusedWithLang: confusedWithLang,
                pronunciationGrade: pronunciationGrade,
                isDelayedTest: isDelayedTest,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLog>(table),
                  BaseReferences<_$AppDb, $ReviewLogsTable, ReviewLog>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ReviewLogsTable,
      ReviewLog,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (ReviewLog, BaseReferences<_$AppDb, $ReviewLogsTable, ReviewLog>),
      ReviewLog,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
}
