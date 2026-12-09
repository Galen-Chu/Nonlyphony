//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'experiments_assignment_get200_response.g.dart';

/// ExperimentsAssignmentGet200Response
///
/// Properties:
/// * [expId] 
/// * [group] 
/// * [minLangs] 
/// * [maxLangs] 
/// * [delayedTestAfterDays] 
@BuiltValue()
abstract class ExperimentsAssignmentGet200Response implements Built<ExperimentsAssignmentGet200Response, ExperimentsAssignmentGet200ResponseBuilder> {
  @BuiltValueField(wireName: r'exp_id')
  String? get expId;

  @BuiltValueField(wireName: r'group')
  ExperimentsAssignmentGet200ResponseGroupEnum? get group;
  // enum groupEnum {  A,  B,  };

  @BuiltValueField(wireName: r'min_langs')
  int? get minLangs;

  @BuiltValueField(wireName: r'max_langs')
  int? get maxLangs;

  @BuiltValueField(wireName: r'delayed_test_after_days')
  int? get delayedTestAfterDays;

  ExperimentsAssignmentGet200Response._();

  factory ExperimentsAssignmentGet200Response([void updates(ExperimentsAssignmentGet200ResponseBuilder b)]) = _$ExperimentsAssignmentGet200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExperimentsAssignmentGet200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExperimentsAssignmentGet200Response> get serializer => _$ExperimentsAssignmentGet200ResponseSerializer();
}

class _$ExperimentsAssignmentGet200ResponseSerializer implements PrimitiveSerializer<ExperimentsAssignmentGet200Response> {
  @override
  final Iterable<Type> types = const [ExperimentsAssignmentGet200Response, _$ExperimentsAssignmentGet200Response];

  @override
  final String wireName = r'ExperimentsAssignmentGet200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExperimentsAssignmentGet200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.expId != null) {
      yield r'exp_id';
      yield serializers.serialize(
        object.expId,
        specifiedType: const FullType(String),
      );
    }
    if (object.group != null) {
      yield r'group';
      yield serializers.serialize(
        object.group,
        specifiedType: const FullType(ExperimentsAssignmentGet200ResponseGroupEnum),
      );
    }
    if (object.minLangs != null) {
      yield r'min_langs';
      yield serializers.serialize(
        object.minLangs,
        specifiedType: const FullType(int),
      );
    }
    if (object.maxLangs != null) {
      yield r'max_langs';
      yield serializers.serialize(
        object.maxLangs,
        specifiedType: const FullType(int),
      );
    }
    if (object.delayedTestAfterDays != null) {
      yield r'delayed_test_after_days';
      yield serializers.serialize(
        object.delayedTestAfterDays,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ExperimentsAssignmentGet200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExperimentsAssignmentGet200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'exp_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.expId = valueDes;
          break;
        case r'group':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ExperimentsAssignmentGet200ResponseGroupEnum),
          ) as ExperimentsAssignmentGet200ResponseGroupEnum?;
          if (valueDes == null) continue;
          result.group = valueDes;
          break;
        case r'min_langs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.minLangs = valueDes;
          break;
        case r'max_langs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.maxLangs = valueDes;
          break;
        case r'delayed_test_after_days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.delayedTestAfterDays = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ExperimentsAssignmentGet200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExperimentsAssignmentGet200ResponseBuilder();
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


class ExperimentsAssignmentGet200ResponseGroupEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'A')
  static const ExperimentsAssignmentGet200ResponseGroupEnum A = _$experimentsAssignmentGet200ResponseGroupEnum_A;
  @BuiltValueEnumConst(wireName: r'B')
  static const ExperimentsAssignmentGet200ResponseGroupEnum B = _$experimentsAssignmentGet200ResponseGroupEnum_B;

  static Serializer<ExperimentsAssignmentGet200ResponseGroupEnum> get serializer => _$experimentsAssignmentGet200ResponseGroupEnumSerializer;

  const ExperimentsAssignmentGet200ResponseGroupEnum._(String name): super(name);

  static BuiltSet<ExperimentsAssignmentGet200ResponseGroupEnum> get values => _$experimentsAssignmentGet200ResponseGroupEnumValues;
  static ExperimentsAssignmentGet200ResponseGroupEnum valueOf(String name) => _$experimentsAssignmentGet200ResponseGroupEnumValueOf(name);
}

