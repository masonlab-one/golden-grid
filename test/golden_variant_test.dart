import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/golden_grid.dart';

void main() {
  GoldenVariant variant(String language, {Brightness brightness = Brightness.light}) =>
      GoldenVariant(device: GoldenDevice.iPad, brightness: brightness, locale: Locale(language));

  test('right-to-left languages draw right to left', () {
    for (final language in ['ar', 'ur', 'he', 'fa', 'ps', 'sd']) {
      expect(variant(language).textDirection, TextDirection.rtl, reason: language);
    }
    for (final language in ['en', 'fr', 'zh', 'hi']) {
      expect(variant(language).textDirection, TextDirection.ltr, reason: language);
    }
  });

  test('a cell is named for its device, brightness and direction', () {
    expect(variant('ur', brightness: Brightness.dark).name, 'iPad dark rtl');
    expect(variant('en').name, 'iPad light ltr');
  });

  test('a landscape cell turns its window', () {
    const turned = GoldenVariant(
      device: GoldenDevice.androidPhone,
      brightness: Brightness.light,
      locale: Locale('en'),
      landscape: true,
    );
    expect(turned.window, const Size(780, 360));
  });
}
