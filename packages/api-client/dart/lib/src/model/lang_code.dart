//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lang_code.g.dart';

/// 目標語言（首批六種；新增語言由設定驅動）
class LangCode extends EnumClass {

  @BuiltValueEnumConst(wireName: r'en')
  static const LangCode en = _$en;
  @BuiltValueEnumConst(wireName: r'ja')
  static const LangCode ja = _$ja;
  @BuiltValueEnumConst(wireName: r'ko')
  static const LangCode ko = _$ko;
  @BuiltValueEnumConst(wireName: r'es')
  static const LangCode es = _$es;
  @BuiltValueEnumConst(wireName: r'fr')
  static const LangCode fr = _$fr;
  @BuiltValueEnumConst(wireName: r'de')
  static const LangCode de = _$de;

  static Serializer<LangCode> get serializer => _$langCodeSerializer;

  const LangCode._(String name): super(name);

  static BuiltSet<LangCode> get values => _$values;
  static LangCode valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class LangCodeMixin = Object with _$LangCodeMixin;

