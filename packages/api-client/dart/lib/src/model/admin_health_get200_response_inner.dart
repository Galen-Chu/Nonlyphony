//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_health_get200_response_inner.g.dart';

/// AdminHealthGet200ResponseInner
///
/// Properties:
/// * [capability] 
/// * [implementation] 
/// * [healthy] 
/// * [p95Ms] 
@BuiltValue()
abstract class AdminHealthGet200ResponseInner implements Built<AdminHealthGet200ResponseInner, AdminHealthGet200ResponseInnerBuilder> {
  @BuiltValueField(wireName: r'capability')
  AdminHealthGet200ResponseInnerCapabilityEnum? get capability;
  // enum capabilityEnum {  translate,  llm,  tts,  asr,  pronounce,  lid,  };

  @BuiltValueField(wireName: r'implementation')
  String? get implementation;

  @BuiltValueField(wireName: r'healthy')
  bool? get healthy;

  @BuiltValueField(wireName: r'p95_ms')
  int? get p95Ms;

  AdminHealthGet200ResponseInner._();

  factory AdminHealthGet200ResponseInner([void updates(AdminHealthGet200ResponseInnerBuilder b)]) = _$AdminHealthGet200ResponseInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminHealthGet200ResponseInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminHealthGet200ResponseInner> get serializer => _$AdminHealthGet200ResponseInnerSerializer();
}

class _$AdminHealthGet200ResponseInnerSerializer implements PrimitiveSerializer<AdminHealthGet200ResponseInner> {
  @override
  final Iterable<Type> types = const [AdminHealthGet200ResponseInner, _$AdminHealthGet200ResponseInner];

  @override
  final String wireName = r'AdminHealthGet200ResponseInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminHealthGet200ResponseInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.capability != null) {
      yield r'capability';
      yield serializers.serialize(
        object.capability,
        specifiedType: const FullType(AdminHealthGet200ResponseInnerCapabilityEnum),
      );
    }
    if (object.implementation != null) {
      yield r'implementation';
      yield serializers.serialize(
        object.implementation,
        specifiedType: const FullType(String),
      );
    }
    if (object.healthy != null) {
      yield r'healthy';
      yield serializers.serialize(
        object.healthy,
        specifiedType: const FullType(bool),
      );
    }
    if (object.p95Ms != null) {
      yield r'p95_ms';
      yield serializers.serialize(
        object.p95Ms,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminHealthGet200ResponseInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminHealthGet200ResponseInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'capability':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AdminHealthGet200ResponseInnerCapabilityEnum),
          ) as AdminHealthGet200ResponseInnerCapabilityEnum?;
          if (valueDes == null) continue;
          result.capability = valueDes;
          break;
        case r'implementation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.implementation = valueDes;
          break;
        case r'healthy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.healthy = valueDes;
          break;
        case r'p95_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.p95Ms = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminHealthGet200ResponseInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminHealthGet200ResponseInnerBuilder();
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


class AdminHealthGet200ResponseInnerCapabilityEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'translate')
  static const AdminHealthGet200ResponseInnerCapabilityEnum translate = _$adminHealthGet200ResponseInnerCapabilityEnum_translate;
  @BuiltValueEnumConst(wireName: r'llm')
  static const AdminHealthGet200ResponseInnerCapabilityEnum llm = _$adminHealthGet200ResponseInnerCapabilityEnum_llm;
  @BuiltValueEnumConst(wireName: r'tts')
  static const AdminHealthGet200ResponseInnerCapabilityEnum tts = _$adminHealthGet200ResponseInnerCapabilityEnum_tts;
  @BuiltValueEnumConst(wireName: r'asr')
  static const AdminHealthGet200ResponseInnerCapabilityEnum asr = _$adminHealthGet200ResponseInnerCapabilityEnum_asr;
  @BuiltValueEnumConst(wireName: r'pronounce')
  static const AdminHealthGet200ResponseInnerCapabilityEnum pronounce = _$adminHealthGet200ResponseInnerCapabilityEnum_pronounce;
  @BuiltValueEnumConst(wireName: r'lid')
  static const AdminHealthGet200ResponseInnerCapabilityEnum lid = _$adminHealthGet200ResponseInnerCapabilityEnum_lid;

  static Serializer<AdminHealthGet200ResponseInnerCapabilityEnum> get serializer => _$adminHealthGet200ResponseInnerCapabilityEnumSerializer;

  const AdminHealthGet200ResponseInnerCapabilityEnum._(String name): super(name);

  static BuiltSet<AdminHealthGet200ResponseInnerCapabilityEnum> get values => _$adminHealthGet200ResponseInnerCapabilityEnumValues;
  static AdminHealthGet200ResponseInnerCapabilityEnum valueOf(String name) => _$adminHealthGet200ResponseInnerCapabilityEnumValueOf(name);
}

