import 'package:flutter/widgets.dart';
import 'package:golden_grid/src/golden_device.dart';
import 'package:intl/intl.dart' show Bidi;

/// One cell of a golden matrix: a device, a brightness and a locale.
@immutable
final class GoldenVariant {
  /// The cell for [device] in [brightness] and [locale].
  const GoldenVariant({required this.device, required this.brightness, required this.locale, this.landscape = false});

  /// The device frame.
  final GoldenDevice device;

  /// Light or dark.
  final Brightness brightness;

  /// The locale the app runs in. Its language sets the text direction.
  final Locale locale;

  /// Whether the device is turned to landscape.
  final bool landscape;

  /// The window the cell is drawn in.
  Size get window => device.windowOf(landscape: landscape);

  /// Right to left for Arabic, Urdu, Hebrew, Persian and the other right-to-left languages; left to right otherwise.
  TextDirection get textDirection => Bidi.isRtlLanguage(locale.toLanguageTag()) ? TextDirection.rtl : TextDirection.ltr;

  /// The cell's label in the golden image, such as `iPhone dark rtl`.
  String get name => '${device.name} ${brightness.name} ${textDirection == TextDirection.rtl ? 'rtl' : 'ltr'}';

  @override
  bool operator ==(Object other) =>
      other is GoldenVariant &&
      other.device == device &&
      other.brightness == brightness &&
      other.locale == locale &&
      other.landscape == landscape;

  @override
  int get hashCode => Object.hash(device, brightness, locale, landscape);

  @override
  String toString() => 'GoldenVariant($name, $locale${landscape ? ', landscape' : ''})';
}
