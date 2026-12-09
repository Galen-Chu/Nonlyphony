//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/native_lang.dart';
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'language_settings.g.dart';

/// LanguageSettings
///
/// Properties:
/// * [nativeLang] 
/// * [targets] - 順序即顯示與和聲播放順序；一般為 2–6 種，A/B 的 A 組為 1 種
/// * [showIpa] 
@BuiltValue()
abstract class LanguageSettings implements Built<LanguageSettings, LanguageSettingsBuilder> {
  @BuiltValueField(wireName: r'native_lang')
  NativeLang get nativeLang;
  // enum nativeLangEnum {  zh-Hant,  en,  };

  /// 順序即顯示與和聲播放順序；一般為 2–6 種，A/B 的 A 組為 1 種
  @BuiltValueField(wireName: r'targets')
  BuiltList<LangCode> get targets;

  @BuiltValueField(wireName: r'show_ipa')
  bool? get showIpa;

  LanguageSettings._();

  factory LanguageSettings([void updates(LanguageSettingsBuilder b)]) = _$LanguageSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LanguageSettingsBuilder b) => b
      ..showIpa = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<LanguageSettings> get serializer => _$LanguageSettingsSerializer();
}

class _$LanguageSettingsSerializer implements PrimitiveSerializer<LanguageSettings> {
  @override
  final Iterable<Type> types = const [LanguageSettings, _$LanguageSettings];

  @override
  final String wireName = r'LanguageSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LanguageSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'native_lang';
    yield serializers.serialize(
      object.nativeLang,
      specifiedType: const FullType(NativeLang),
    );
    yield r'targets';
    yield serializers.serialize(
      object.targets,
      specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
    );
    if (object.showIpa != null) {
      yield r'show_ipa';
      yield serializers.serialize(
        object.showIpa,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    LanguageSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LanguageSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'native_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NativeLang),
          ) as NativeLang;
          result.nativeLang = valueDes;
          break;
        case r'targets':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
          ) as BuiltList<LangCode>;
          result.targets.replace(valueDes);
          break;
        case r'show_ipa':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.showIpa = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LanguageSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LanguageSettingsBuilder();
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


