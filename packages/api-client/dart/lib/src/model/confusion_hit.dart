//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'confusion_hit.g.dart';

/// ConfusionHit
///
/// Properties:
/// * [ruleId] 
/// * [type] 
/// * [lang] 
/// * [start] 
/// * [end] 
/// * [explanation] 
@BuiltValue()
abstract class ConfusionHit implements Built<ConfusionHit, ConfusionHitBuilder> {
  @BuiltValueField(wireName: r'rule_id')
  String? get ruleId;

  @BuiltValueField(wireName: r'type')
  String? get type;

  @BuiltValueField(wireName: r'lang')
  LangCode? get lang;
  // enum langEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'start')
  int? get start;

  @BuiltValueField(wireName: r'end')
  int? get end;

  @BuiltValueField(wireName: r'explanation')
  String? get explanation;

  ConfusionHit._();

  factory ConfusionHit([void updates(ConfusionHitBuilder b)]) = _$ConfusionHit;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConfusionHitBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConfusionHit> get serializer => _$ConfusionHitSerializer();
}

class _$ConfusionHitSerializer implements PrimitiveSerializer<ConfusionHit> {
  @override
  final Iterable<Type> types = const [ConfusionHit, _$ConfusionHit];

  @override
  final String wireName = r'ConfusionHit';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConfusionHit object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.ruleId != null) {
      yield r'rule_id';
      yield serializers.serialize(
        object.ruleId,
        specifiedType: const FullType(String),
      );
    }
    if (object.type != null) {
      yield r'type';
      yield serializers.serialize(
        object.type,
        specifiedType: const FullType(String),
      );
    }
    if (object.lang != null) {
      yield r'lang';
      yield serializers.serialize(
        object.lang,
        specifiedType: const FullType(LangCode),
      );
    }
    if (object.start != null) {
      yield r'start';
      yield serializers.serialize(
        object.start,
        specifiedType: const FullType(int),
      );
    }
    if (object.end != null) {
      yield r'end';
      yield serializers.serialize(
        object.end,
        specifiedType: const FullType(int),
      );
    }
    if (object.explanation != null) {
      yield r'explanation';
      yield serializers.serialize(
        object.explanation,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ConfusionHit object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConfusionHitBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'rule_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ruleId = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.type = valueDes;
          break;
        case r'lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LangCode),
          ) as LangCode?;
          if (valueDes == null) continue;
          result.lang = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.start = valueDes;
          break;
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.end = valueDes;
          break;
        case r'explanation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.explanation = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConfusionHit deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConfusionHitBuilder();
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


