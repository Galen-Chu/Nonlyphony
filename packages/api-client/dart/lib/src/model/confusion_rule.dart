//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/confusion_rule_explanation.dart';
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'confusion_rule.g.dart';

/// ConfusionRule
///
/// Properties:
/// * [ruleId] 
/// * [type] 
/// * [langA] 
/// * [langB] 
/// * [pattern] 
/// * [explanation] 
/// * [enabled] 
@BuiltValue()
abstract class ConfusionRule implements Built<ConfusionRule, ConfusionRuleBuilder> {
  @BuiltValueField(wireName: r'rule_id')
  String get ruleId;

  @BuiltValueField(wireName: r'type')
  ConfusionRuleTypeEnum get type;
  // enum typeEnum {  pronunciation,  false_friend,  spelling,  word_order,  };

  @BuiltValueField(wireName: r'lang_a')
  LangCode get langA;
  // enum langAEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'lang_b')
  String? get langB;

  @BuiltValueField(wireName: r'pattern')
  JsonObject get pattern;

  @BuiltValueField(wireName: r'explanation')
  ConfusionRuleExplanation get explanation;

  @BuiltValueField(wireName: r'enabled')
  bool? get enabled;

  ConfusionRule._();

  factory ConfusionRule([void updates(ConfusionRuleBuilder b)]) = _$ConfusionRule;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConfusionRuleBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConfusionRule> get serializer => _$ConfusionRuleSerializer();
}

class _$ConfusionRuleSerializer implements PrimitiveSerializer<ConfusionRule> {
  @override
  final Iterable<Type> types = const [ConfusionRule, _$ConfusionRule];

  @override
  final String wireName = r'ConfusionRule';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConfusionRule object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'rule_id';
    yield serializers.serialize(
      object.ruleId,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(ConfusionRuleTypeEnum),
    );
    yield r'lang_a';
    yield serializers.serialize(
      object.langA,
      specifiedType: const FullType(LangCode),
    );
    if (object.langB != null) {
      yield r'lang_b';
      yield serializers.serialize(
        object.langB,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'pattern';
    yield serializers.serialize(
      object.pattern,
      specifiedType: const FullType(JsonObject),
    );
    yield r'explanation';
    yield serializers.serialize(
      object.explanation,
      specifiedType: const FullType(ConfusionRuleExplanation),
    );
    if (object.enabled != null) {
      yield r'enabled';
      yield serializers.serialize(
        object.enabled,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ConfusionRule object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConfusionRuleBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'rule_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.ruleId = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ConfusionRuleTypeEnum),
          ) as ConfusionRuleTypeEnum;
          result.type = valueDes;
          break;
        case r'lang_a':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LangCode),
          ) as LangCode;
          result.langA = valueDes;
          break;
        case r'lang_b':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.langB = valueDes;
          break;
        case r'pattern':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JsonObject),
          ) as JsonObject;
          result.pattern = valueDes;
          break;
        case r'explanation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ConfusionRuleExplanation),
          ) as ConfusionRuleExplanation;
          result.explanation.replace(valueDes);
          break;
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.enabled = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConfusionRule deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConfusionRuleBuilder();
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


class ConfusionRuleTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pronunciation')
  static const ConfusionRuleTypeEnum pronunciation = _$confusionRuleTypeEnum_pronunciation;
  @BuiltValueEnumConst(wireName: r'false_friend')
  static const ConfusionRuleTypeEnum falseFriend = _$confusionRuleTypeEnum_falseFriend;
  @BuiltValueEnumConst(wireName: r'spelling')
  static const ConfusionRuleTypeEnum spelling = _$confusionRuleTypeEnum_spelling;
  @BuiltValueEnumConst(wireName: r'word_order')
  static const ConfusionRuleTypeEnum wordOrder = _$confusionRuleTypeEnum_wordOrder;

  static Serializer<ConfusionRuleTypeEnum> get serializer => _$confusionRuleTypeEnumSerializer;

  const ConfusionRuleTypeEnum._(String name): super(name);

  static BuiltSet<ConfusionRuleTypeEnum> get values => _$confusionRuleTypeEnumValues;
  static ConfusionRuleTypeEnum valueOf(String name) => _$confusionRuleTypeEnumValueOf(name);
}

