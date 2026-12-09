//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'phrase_variant.g.dart';

/// PhraseVariant
///
/// Properties:
/// * [variantId] 
/// * [phraseId] 
/// * [lang] 
/// * [text] 
/// * [romanization] 
/// * [ipa] 
/// * [register] 
/// * [isSource] - 輸入語言即此語言，顯示「原文」
/// * [reviewed] - 人工校對過
/// * [cached] 
/// * [provider] 
@BuiltValue()
abstract class PhraseVariant implements Built<PhraseVariant, PhraseVariantBuilder> {
  @BuiltValueField(wireName: r'variant_id')
  String get variantId;

  @BuiltValueField(wireName: r'phrase_id')
  String get phraseId;

  @BuiltValueField(wireName: r'lang')
  LangCode get lang;
  // enum langEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'romanization')
  String? get romanization;

  @BuiltValueField(wireName: r'ipa')
  String? get ipa;

  @BuiltValueField(wireName: r'register')
  PhraseVariantRegisterEnum? get register;
  // enum registerEnum {  neutral,  formal,  casual,  };

  /// 輸入語言即此語言，顯示「原文」
  @BuiltValueField(wireName: r'is_source')
  bool? get isSource;

  /// 人工校對過
  @BuiltValueField(wireName: r'reviewed')
  bool? get reviewed;

  @BuiltValueField(wireName: r'cached')
  bool? get cached;

  @BuiltValueField(wireName: r'provider')
  String? get provider;

  PhraseVariant._();

  factory PhraseVariant([void updates(PhraseVariantBuilder b)]) = _$PhraseVariant;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PhraseVariantBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PhraseVariant> get serializer => _$PhraseVariantSerializer();
}

class _$PhraseVariantSerializer implements PrimitiveSerializer<PhraseVariant> {
  @override
  final Iterable<Type> types = const [PhraseVariant, _$PhraseVariant];

  @override
  final String wireName = r'PhraseVariant';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PhraseVariant object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'variant_id';
    yield serializers.serialize(
      object.variantId,
      specifiedType: const FullType(String),
    );
    yield r'phrase_id';
    yield serializers.serialize(
      object.phraseId,
      specifiedType: const FullType(String),
    );
    yield r'lang';
    yield serializers.serialize(
      object.lang,
      specifiedType: const FullType(LangCode),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    if (object.romanization != null) {
      yield r'romanization';
      yield serializers.serialize(
        object.romanization,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.ipa != null) {
      yield r'ipa';
      yield serializers.serialize(
        object.ipa,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.register != null) {
      yield r'register';
      yield serializers.serialize(
        object.register,
        specifiedType: const FullType(PhraseVariantRegisterEnum),
      );
    }
    if (object.isSource != null) {
      yield r'is_source';
      yield serializers.serialize(
        object.isSource,
        specifiedType: const FullType(bool),
      );
    }
    if (object.reviewed != null) {
      yield r'reviewed';
      yield serializers.serialize(
        object.reviewed,
        specifiedType: const FullType(bool),
      );
    }
    if (object.cached != null) {
      yield r'cached';
      yield serializers.serialize(
        object.cached,
        specifiedType: const FullType(bool),
      );
    }
    if (object.provider != null) {
      yield r'provider';
      yield serializers.serialize(
        object.provider,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PhraseVariant object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PhraseVariantBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'variant_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.variantId = valueDes;
          break;
        case r'phrase_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.phraseId = valueDes;
          break;
        case r'lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LangCode),
          ) as LangCode;
          result.lang = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'romanization':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.romanization = valueDes;
          break;
        case r'ipa':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ipa = valueDes;
          break;
        case r'register':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PhraseVariantRegisterEnum),
          ) as PhraseVariantRegisterEnum?;
          if (valueDes == null) continue;
          result.register = valueDes;
          break;
        case r'is_source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isSource = valueDes;
          break;
        case r'reviewed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.reviewed = valueDes;
          break;
        case r'cached':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.cached = valueDes;
          break;
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.provider = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PhraseVariant deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PhraseVariantBuilder();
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


class PhraseVariantRegisterEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'neutral')
  static const PhraseVariantRegisterEnum neutral = _$phraseVariantRegisterEnum_neutral;
  @BuiltValueEnumConst(wireName: r'formal')
  static const PhraseVariantRegisterEnum formal = _$phraseVariantRegisterEnum_formal;
  @BuiltValueEnumConst(wireName: r'casual')
  static const PhraseVariantRegisterEnum casual = _$phraseVariantRegisterEnum_casual;

  static Serializer<PhraseVariantRegisterEnum> get serializer => _$phraseVariantRegisterEnumSerializer;

  const PhraseVariantRegisterEnum._(String name): super(name);

  static BuiltSet<PhraseVariantRegisterEnum> get values => _$phraseVariantRegisterEnumValues;
  static PhraseVariantRegisterEnum valueOf(String name) => _$phraseVariantRegisterEnumValueOf(name);
}

