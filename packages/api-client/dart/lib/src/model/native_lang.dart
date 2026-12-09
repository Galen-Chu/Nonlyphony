//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'native_lang.g.dart';

class NativeLang extends EnumClass {

  @BuiltValueEnumConst(wireName: r'zh-Hant')
  static const NativeLang zhHant = _$zhHant;
  @BuiltValueEnumConst(wireName: r'en')
  static const NativeLang en = _$en;

  static Serializer<NativeLang> get serializer => _$nativeLangSerializer;

  const NativeLang._(String name): super(name);

  static BuiltSet<NativeLang> get values => _$values;
  static NativeLang valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class NativeLangMixin = Object with _$NativeLangMixin;

