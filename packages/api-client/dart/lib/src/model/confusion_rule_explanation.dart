//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'confusion_rule_explanation.g.dart';

/// ConfusionRuleExplanation
///
/// Properties:
/// * [zhHant] 
/// * [en] 
@BuiltValue()
abstract class ConfusionRuleExplanation implements Built<ConfusionRuleExplanation, ConfusionRuleExplanationBuilder> {
  @BuiltValueField(wireName: r'zh-Hant')
  String? get zhHant;

  @BuiltValueField(wireName: r'en')
  String? get en;

  ConfusionRuleExplanation._();

  factory ConfusionRuleExplanation([void updates(ConfusionRuleExplanationBuilder b)]) = _$ConfusionRuleExplanation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConfusionRuleExplanationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConfusionRuleExplanation> get serializer => _$ConfusionRuleExplanationSerializer();
}

class _$ConfusionRuleExplanationSerializer implements PrimitiveSerializer<ConfusionRuleExplanation> {
  @override
  final Iterable<Type> types = const [ConfusionRuleExplanation, _$ConfusionRuleExplanation];

  @override
  final String wireName = r'ConfusionRuleExplanation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConfusionRuleExplanation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.zhHant != null) {
      yield r'zh-Hant';
      yield serializers.serialize(
        object.zhHant,
        specifiedType: const FullType(String),
      );
    }
    if (object.en != null) {
      yield r'en';
      yield serializers.serialize(
        object.en,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ConfusionRuleExplanation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConfusionRuleExplanationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'zh-Hant':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.zhHant = valueDes;
          break;
        case r'en':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.en = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConfusionRuleExplanation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConfusionRuleExplanationBuilder();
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


