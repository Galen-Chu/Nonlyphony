//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/admin_settings_daily_limits.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_settings.g.dart';

/// AdminSettings
///
/// Properties:
/// * [dailyLimits] 
/// * [implementations] - 每個能力的實作清單與啟用順序，例如 {\"translate\":[\"madlad400-3b\",\"opus-mt\"]}
@BuiltValue()
abstract class AdminSettings implements Built<AdminSettings, AdminSettingsBuilder> {
  @BuiltValueField(wireName: r'daily_limits')
  AdminSettingsDailyLimits? get dailyLimits;

  /// 每個能力的實作清單與啟用順序，例如 {\"translate\":[\"madlad400-3b\",\"opus-mt\"]}
  @BuiltValueField(wireName: r'implementations')
  BuiltMap<String, BuiltList<String>>? get implementations;

  AdminSettings._();

  factory AdminSettings([void updates(AdminSettingsBuilder b)]) = _$AdminSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminSettingsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminSettings> get serializer => _$AdminSettingsSerializer();
}

class _$AdminSettingsSerializer implements PrimitiveSerializer<AdminSettings> {
  @override
  final Iterable<Type> types = const [AdminSettings, _$AdminSettings];

  @override
  final String wireName = r'AdminSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.dailyLimits != null) {
      yield r'daily_limits';
      yield serializers.serialize(
        object.dailyLimits,
        specifiedType: const FullType.nullable(AdminSettingsDailyLimits),
      );
    }
    if (object.implementations != null) {
      yield r'implementations';
      yield serializers.serialize(
        object.implementations,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(String)])]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'daily_limits':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AdminSettingsDailyLimits),
          ) as AdminSettingsDailyLimits?;
          if (valueDes == null) continue;
          result.dailyLimits.replace(valueDes);
          break;
        case r'implementations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(String)])]),
          ) as BuiltMap<String, BuiltList<String>>?;
          if (valueDes == null) continue;
          result.implementations.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminSettingsBuilder();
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


