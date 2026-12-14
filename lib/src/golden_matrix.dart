import 'dart:async';
import 'dart:io' show Platform;

import 'package:alchemist/alchemist.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/src/golden_device.dart';
import 'package:golden_grid/src/golden_host.dart';
import 'package:golden_grid/src/golden_variant.dart';

/// Plays a gesture or opens an overlay in a golden scenario, after its first frames.
typedef GoldenInteraction = Future<void> Function(WidgetTester tester);

/// The matrix a golden is drawn in: which devices, brightnesses and locales, and the app that hosts each cell.
///
/// The image has a row per device; each row holds every brightness in every locale.
@immutable
final class GoldenMatrix {
  /// A matrix of [devices] x [brightnesses] x [locales], each cell drawn inside [host].
  const GoldenMatrix({
    this.devices = GoldenDevice.all,
    this.brightnesses = const [Brightness.light, Brightness.dark],
    this.locales = const [Locale('en'), Locale('ar')],
    this.host,
  });

  /// The tag every golden test from [goldenMatrixTest] carries. Declare it in your package's `dart_test.yaml`.
  static const String tag = 'golden';

  /// The share of pixels that may differ from a golden on macOS and Windows: 1 %.
  ///
  /// CI goldens draw text as blocks, but each platform's rasteriser still anti-aliases rounded corners and part-pixel
  /// edges slightly differently, so an image made on Linux differs by a fraction of a percent on the other hosts.
  /// Linux, where CI usually writes and checks the images, compares exactly.
  static const double hostTolerance = 0.01;

  /// Alchemist's configuration for the matrix: CI goldens only (text drawn as blocks), so the committed images can be
  /// checked on Linux, macOS and Windows; platform goldens stay off.
  ///
  /// [diffThreshold] is the share of pixels (0 to 1) that may differ before a golden fails. By default it is 0 on
  /// Linux and [hostTolerance] elsewhere.
  static AlchemistConfig configOf({double? diffThreshold}) => AlchemistConfig(
    platformGoldensConfig: const PlatformGoldensConfig(enabled: false),
    ciGoldensConfig: CiGoldensConfig(diffThreshold: diffThreshold ?? (Platform.isLinux ? 0 : hostTolerance)),
  );

  /// [configOf] with its default threshold for this host.
  static AlchemistConfig get config => configOf();

  /// For `test/flutter_test_config.dart`: runs every test in the package with [configOf].
  ///
  /// ```dart
  /// Future<void> testExecutable(FutureOr<void> Function() testMain) => GoldenMatrix.configure(testMain);
  /// ```
  static Future<void> configure(FutureOr<void> Function() testMain, {double? diffThreshold}) =>
      AlchemistConfig.runWithConfig(
        config: configOf(diffThreshold: diffThreshold),
        run: () async => testMain(),
      );

  /// The device frames, one row each.
  final List<GoldenDevice> devices;

  /// The brightnesses in each row.
  final List<Brightness> brightnesses;

  /// The locales in each row. Include a right-to-left one, such as Arabic or Urdu, to catch direction bugs.
  final List<Locale> locales;

  /// The app each cell is drawn in; [GoldenHost.material] when null.
  final GoldenHostBuilder? host;

  /// Every cell, row by row: devices, then brightnesses, then locales.
  List<GoldenVariant> variants({bool landscape = false}) => [
    for (final device in devices)
      for (final brightness in brightnesses)
        for (final locale in locales)
          GoldenVariant(device: device, brightness: brightness, locale: locale, landscape: landscape),
  ];

  /// A copy with the given fields replaced.
  GoldenMatrix copyWith({
    List<GoldenDevice>? devices,
    List<Brightness>? brightnesses,
    List<Locale>? locales,
    GoldenHostBuilder? host,
  }) => GoldenMatrix(
    devices: devices ?? this.devices,
    brightnesses: brightnesses ?? this.brightnesses,
    locales: locales ?? this.locales,
    host: host ?? this.host,
  );

  /// Lets images and SVGs decode and the first frames run, then pumps 400 ms more. It never waits to settle, so an
  /// infinite animation (a spinner) doesn't hang the test.
  static Future<void> pump(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // A sheet or dialog opened after the first frame decodes its images here; the clock stays put.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }

  /// [variant]'s cell: [builder]'s widget inside [host], [height] high or the window's full height, with the
  /// window's size in the [MediaQuery] so breakpoints read the device. What is drawn past the edges is clipped, so a
  /// route sliding in stays in its own cell. Safe-area padding is zero; on-screen keyboard insets a test sets on
  /// `tester.view` are kept.
  ///
  /// With [switched], the cell starts in the other brightness and turns to the variant's own once [switched] is
  /// true, as a user's theme switch does.
  static Widget frame({
    required GoldenVariant variant,
    required WidgetBuilder builder,
    GoldenHostBuilder? host,
    double? height,
    ValueListenable<bool>? switched,
  }) {
    if (switched != null) {
      final other = variant.brightness == Brightness.light ? Brightness.dark : Brightness.light;
      return ValueListenableBuilder<bool>(
        valueListenable: switched,
        builder: (_, on, _) => frame(
          variant: on
              ? variant
              : GoldenVariant(
                  device: variant.device,
                  brightness: other,
                  locale: variant.locale,
                  landscape: variant.landscape,
                ),
          builder: builder,
          host: host,
          height: height,
        ),
      );
    }
    final window = variant.window;
    final hostBuilder = host ?? GoldenHost.material();
    return Builder(
      builder: (context) => MediaQuery(
        data: (MediaQuery.maybeOf(context) ?? const MediaQueryData()).copyWith(
          size: window,
          platformBrightness: variant.brightness,
          padding: EdgeInsets.zero,
          viewPadding: EdgeInsets.zero,
        ),
        child: ClipRect(
          child: SizedBox(
            width: window.width,
            height: height ?? window.height,
            child: hostBuilder(variant, Builder(builder: builder)),
          ),
        ),
      ),
    );
  }

  /// For a plain widget test: pumps [child] in [variant]'s cell, with the test window set to the device's size.
  /// The window is reset when the test ends.
  static Future<void> pumpFrame(
    WidgetTester tester,
    Widget child, {
    GoldenVariant variant = const GoldenVariant(
      device: GoldenDevice.androidPhone,
      brightness: Brightness.light,
      locale: Locale('en'),
    ),
    GoldenHostBuilder? host,
  }) async {
    tester.view
      ..physicalSize = variant.window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(frame(variant: variant, host: host, builder: (_) => child));
    await pump(tester);
  }
}

/// Declares a golden test that draws [builder]'s widget in every cell of [matrix], in one image named [fileName]
/// (written under `goldens/ci/` next to the test).
///
/// [height] crops each cell, which suits a lone component; leave it null for full screens. [landscape] turns every
/// device. [interact] runs after the first frames (tap, scroll, open a sheet), and its result is pumped again. With
/// [switchBrightness], each cell starts in the other brightness and turns to its own after [interact], which catches
/// colours that don't follow a live theme change; an overlay opened in [interact] must follow too.
///
/// Call it from `main()` like `testWidgets`. Run `flutter test --update-goldens` to write or refresh the images.
void goldenMatrixTest(
  String description, {
  required String fileName,
  required WidgetBuilder builder,
  GoldenMatrix matrix = const GoldenMatrix(),
  double? height,
  bool landscape = false,
  GoldenInteraction? interact,
  bool switchBrightness = false,
  bool skip = false,
  List<String> tags = const [GoldenMatrix.tag],
}) {
  final switched = switchBrightness ? ValueNotifier<bool>(false) : null;
  unawaited(
    goldenTest(
      description,
      fileName: fileName,
      skip: skip,
      tags: tags,
      pumpBeforeTest: (tester) async {
        switched?.value = false;
        await GoldenMatrix.pump(tester);
        if (interact != null) {
          await interact(tester);
          await GoldenMatrix.pump(tester);
        }
        if (switched != null) {
          switched.value = true;
          // Material and Cupertino ease a theme change over about 200 ms; run it out before the image.
          for (var step = 0; step < 4; step++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
          await GoldenMatrix.pump(tester);
        }
      },
      builder: () => GoldenTestGroup(
        columns: matrix.brightnesses.length * matrix.locales.length,
        children: [
          for (final variant in matrix.variants(landscape: landscape))
            GoldenTestScenario(
              name: variant.name,
              child: GoldenMatrix.frame(
                variant: variant,
                builder: builder,
                host: matrix.host,
                height: height,
                switched: switched,
              ),
            ),
        ],
      ),
    ),
  );
}
