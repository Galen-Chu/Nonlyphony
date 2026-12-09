//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/native_lang.dart';
import 'package:nonlyphony_api/src/model/contrast_note_alignment_inner.dart';
import 'package:nonlyphony_api/src/model/contrast_note_sections_inner.dart';
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contrast_note.g.dart';

/// 結構定義見 docs/05-learning-engine.md §4
///
/// Properties:
/// * [explainLang] 
/// * [langs] 
/// * [summary] 
/// * [sections] 
/// * [alignment] - 詞對齊群組（FR-10），每組為各語言中同義的詞
/// * [machineGenerated] 
@BuiltValue()
abstract class ContrastNote implements Built<ContrastNote, ContrastNoteBuilder> {
  @BuiltValueField(wireName: r'explain_lang')
  NativeLang get explainLang;
  // enum explainLangEnum {  zh-Hant,  en,  };

  @BuiltValueField(wireName: r'langs')
  BuiltList<LangCode> get langs;

  @BuiltValueField(wireName: r'summary')
  String? get summary;

  @BuiltValueField(wireName: r'sections')
  BuiltList<ContrastNoteSectionsInner> get sections;

  /// 詞對齊群組（FR-10），每組為各語言中同義的詞
  @BuiltValueField(wireName: r'alignment')
  BuiltList<ContrastNoteAlignmentInner>? get alignment;

  @BuiltValueField(wireName: r'machine_generated')
  ContrastNoteMachineGeneratedEnum? get machineGenerated;
  // enum machineGeneratedEnum {  true,  };

  ContrastNote._();

  factory ContrastNote([void updates(ContrastNoteBuilder b)]) = _$ContrastNote;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContrastNoteBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContrastNote> get serializer => _$ContrastNoteSerializer();
}

class _$ContrastNoteSerializer implements PrimitiveSerializer<ContrastNote> {
  @override
  final Iterable<Type> types = const [ContrastNote, _$ContrastNote];

  @override
  final String wireName = r'ContrastNote';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContrastNote object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'explain_lang';
    yield serializers.serialize(
      object.explainLang,
      specifiedType: const FullType(NativeLang),
    );
    yield r'langs';
    yield serializers.serialize(
      object.langs,
      specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
    );
    if (object.summary != null) {
      yield r'summary';
      yield serializers.serialize(
        object.summary,
        specifiedType: const FullType(String),
      );
    }
    yield r'sections';
    yield serializers.serialize(
      object.sections,
      specifiedType: const FullType(BuiltList, [FullType(ContrastNoteSectionsInner)]),
    );
    if (object.alignment != null) {
      yield r'alignment';
      yield serializers.serialize(
        object.alignment,
        specifiedType: const FullType(BuiltList, [FullType(ContrastNoteAlignmentInner)]),
      );
    }
    if (object.machineGenerated != null) {
      yield r'machine_generated';
      yield serializers.serialize(
        object.machineGenerated,
        specifiedType: const FullType(ContrastNoteMachineGeneratedEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ContrastNote object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContrastNoteBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'explain_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NativeLang),
          ) as NativeLang;
          result.explainLang = valueDes;
          break;
        case r'langs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
          ) as BuiltList<LangCode>;
          result.langs.replace(valueDes);
          break;
        case r'summary':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.summary = valueDes;
          break;
        case r'sections':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ContrastNoteSectionsInner)]),
          ) as BuiltList<ContrastNoteSectionsInner>;
          result.sections.replace(valueDes);
          break;
        case r'alignment':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ContrastNoteAlignmentInner)]),
          ) as BuiltList<ContrastNoteAlignmentInner>?;
          if (valueDes == null) continue;
          result.alignment.replace(valueDes);
          break;
        case r'machine_generated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ContrastNoteMachineGeneratedEnum),
          ) as ContrastNoteMachineGeneratedEnum?;
          if (valueDes == null) continue;
          result.machineGenerated = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContrastNote deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContrastNoteBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class ContrastNoteMachineGeneratedEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const ContrastNoteMachineGeneratedEnum true_ = _$contrastNoteMachineGeneratedEnum_true_;

  static Serializer<ContrastNoteMachineGeneratedEnum> get serializer => _$contrastNoteMachineGeneratedEnumSerializer;

  const ContrastNoteMachineGeneratedEnum._(String name): super(name);

  static BuiltSet<ContrastNoteMachineGeneratedEnum> get values => _$contrastNoteMachineGeneratedEnumValues;
  static ContrastNoteMachineGeneratedEnum valueOf(String name) => _$contrastNoteMachineGeneratedEnumValueOf(name);
}

