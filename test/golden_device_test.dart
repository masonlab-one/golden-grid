import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/golden_grid.dart';

void main() {
  test('the presets are common phone and tablet sizes, each standing for its platform', () {
    expect(GoldenDevice.androidPhone.size, const Size(360, 780));
    expect(GoldenDevice.iPhone.size, const Size(390, 844));
    expect(GoldenDevice.androidTablet.size, const Size(800, 1280));
    expect(GoldenDevice.iPad.size, const Size(820, 1180));
    expect(GoldenDevice.iPhone.platform, TargetPlatform.iOS);
    expect(GoldenDevice.androidTablet.platform, TargetPlatform.android);
    expect(GoldenDevice.all, [...GoldenDevice.phones, ...GoldenDevice.tablets]);
  });

  test('a device is a tablet from 600 logical pixels on its shortest side', () {
    expect(GoldenDevice.phones.map((device) => device.isTablet), everyElement(isFalse));
    expect(GoldenDevice.tablets.map((device) => device.isTablet), everyElement(isTrue));
  });

  test('landscape turns the window a quarter', () {
    expect(GoldenDevice.iPad.windowOf(), const Size(820, 1180));
    expect(GoldenDevice.iPad.windowOf(landscape: true), const Size(1180, 820));
  });

  test('devices compare by value', () {
    expect(const GoldenDevice('androidPhone', Size(360, 780)), GoldenDevice.androidPhone);
    expect(
      const GoldenDevice('androidPhone', Size(360, 780), platform: TargetPlatform.iOS) == GoldenDevice.androidPhone,
      isFalse,
    );
  });
}
