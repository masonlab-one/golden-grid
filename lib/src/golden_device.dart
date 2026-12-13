import 'package:flutter/widgets.dart';

/// A device frame a golden is drawn in: a logical window size and the platform it stands for.
///
/// The presets are common phone and tablet sizes. Make your own for any other device:
///
/// ```dart
/// const foldable = GoldenDevice('foldable', Size(673, 841), platform: TargetPlatform.android);
/// ```
@immutable
final class GoldenDevice {
  /// A device called [name] with a window of [size] logical pixels, standing for [platform].
  const GoldenDevice(this.name, this.size, {this.platform = TargetPlatform.android});

  /// A typical Android phone, 360 x 780.
  static const GoldenDevice androidPhone = GoldenDevice('androidPhone', Size(360, 780));

  /// A typical iPhone, 390 x 844.
  static const GoldenDevice iPhone = GoldenDevice('iPhone', Size(390, 844), platform: TargetPlatform.iOS);

  /// A typical Android tablet, 800 x 1280.
  static const GoldenDevice androidTablet = GoldenDevice('androidTablet', Size(800, 1280));

  /// A typical iPad, 820 x 1180.
  static const GoldenDevice iPad = GoldenDevice('iPad', Size(820, 1180), platform: TargetPlatform.iOS);

  /// Both phones.
  static const List<GoldenDevice> phones = [androidPhone, iPhone];

  /// Both tablets.
  static const List<GoldenDevice> tablets = [androidTablet, iPad];

  /// Every preset: both phones, then both tablets.
  static const List<GoldenDevice> all = [androidPhone, iPhone, androidTablet, iPad];

  /// The name shown on the device's row in the golden image.
  final String name;

  /// The window in logical pixels, held upright.
  final Size size;

  /// The platform the device stands for. The built-in hosts pass it to the app's theme, so Material widgets adapt.
  final TargetPlatform platform;

  /// Whether it is a tablet: its shortest side is at least 600 logical pixels.
  bool get isTablet => size.shortestSide >= 600;

  /// The window: [size] upright, or turned a quarter for [landscape].
  Size windowOf({bool landscape = false}) => landscape ? size.flipped : size;

  @override
  bool operator ==(Object other) =>
      other is GoldenDevice && other.name == name && other.size == size && other.platform == platform;

  @override
  int get hashCode => Object.hash(name, size, platform);

  @override
  String toString() => 'GoldenDevice($name, ${size.width.toStringAsFixed(0)}x${size.height.toStringAsFixed(0)})';
}
