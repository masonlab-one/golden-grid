import 'dart:io' show Platform;

import 'package:alchemist/alchemist.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/golden_grid.dart';
import 'package:material_ui/material_ui.dart';

const _phones = GoldenMatrix(devices: GoldenDevice.phones);

Widget _label(BuildContext context) => Center(
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(start: 24, end: 8, top: 4, bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text('Active', style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer)),
        ],
      ),
    ),
  ),
);

void main() {
  // Alchemist reads its configuration when a golden is declared, so check it there.
  final declared = AlchemistConfig.current();

  test('only CI goldens run, and the tests are declared under that configuration', () {
    expect(GoldenMatrix.config.platformGoldensConfig.enabled, isFalse);
    expect(GoldenMatrix.config.ciGoldensConfig.enabled, isTrue);
    expect(declared.platformGoldensConfig.enabled, isFalse);
  });

  test('goldens compare exactly on Linux and within the host tolerance elsewhere', () {
    final expected = Platform.isLinux ? 0.0 : GoldenMatrix.hostTolerance;
    expect(GoldenMatrix.config.ciGoldensConfig.diffThreshold, expected);
    expect(declared.ciGoldensConfig.diffThreshold, expected);
    expect(GoldenMatrix.configOf(diffThreshold: 0.05).ciGoldensConfig.diffThreshold, 0.05);
  });

  test('the matrix lists its cells row by row: devices, then brightnesses, then locales', () {
    final names = _phones.variants().map((variant) => variant.name);
    expect(names, [
      'androidPhone light ltr',
      'androidPhone light rtl',
      'androidPhone dark ltr',
      'androidPhone dark rtl',
      'iPhone light ltr',
      'iPhone light rtl',
      'iPhone dark ltr',
      'iPhone dark rtl',
    ]);
    expect(const GoldenMatrix().variants(), hasLength(16));
    expect(_phones.variants(landscape: true).every((variant) => variant.landscape), isTrue);
  });

  test('copyWith replaces only what it is given', () {
    final light = _phones.copyWith(brightnesses: [Brightness.light]);
    expect(light.devices, GoldenDevice.phones);
    expect(light.brightnesses, [Brightness.light]);
    expect(light.locales, _phones.locales);
  });

  testWidgets('the frame gives the app the device window, brightness, platform and direction', (tester) async {
    await GoldenMatrix.pumpFrame(
      tester,
      const Text('Hi'),
      variant: const GoldenVariant(device: GoldenDevice.iPad, brightness: Brightness.dark, locale: Locale('ur')),
    );
    final context = tester.element(find.text('Hi'));

    expect(MediaQuery.sizeOf(context), const Size(820, 1180));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(Theme.of(context).platform, TargetPlatform.iOS);
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Localizations.localeOf(context), const Locale('ur'));
  });

  testWidgets('a custom theme keeps the device platform', (tester) async {
    await GoldenMatrix.pumpFrame(
      tester,
      const Text('Hi'),
      host: GoldenHost.material(
        theme: (variant) => ThemeData(brightness: variant.brightness, colorSchemeSeed: Colors.teal),
      ),
    );
    final theme = Theme.of(tester.element(find.text('Hi')));

    expect(theme.platform, TargetPlatform.android);
    expect(theme.colorScheme.brightness, Brightness.light);
  });

  testWidgets('the adaptive host draws Apple devices with Cupertino and the rest with Material', (tester) async {
    final host = GoldenHost.adaptive();
    await GoldenMatrix.pumpFrame(
      tester,
      const Text('Hi'),
      host: host,
      variant: const GoldenVariant(device: GoldenDevice.iPhone, brightness: Brightness.dark, locale: Locale('en')),
    );
    expect(find.byType(CupertinoApp), findsOneWidget);
    expect(CupertinoTheme.brightnessOf(tester.element(find.text('Hi'))), Brightness.dark);

    await tester.pumpWidget(const SizedBox.shrink());
    await GoldenMatrix.pumpFrame(tester, const Text('Hi'), host: host);
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('a switched frame starts in the other brightness and turns to its own when switched', (tester) async {
    final switched = ValueNotifier<bool>(false);
    addTearDown(switched.dispose);
    await tester.pumpWidget(
      GoldenMatrix.frame(
        variant: const GoldenVariant(
          device: GoldenDevice.androidPhone,
          brightness: Brightness.dark,
          locale: Locale('en'),
        ),
        switched: switched,
        builder: (_) => const Text('Hi'),
      ),
    );
    await GoldenMatrix.pump(tester);
    expect(Theme.of(tester.element(find.text('Hi'))).brightness, Brightness.light);

    switched.value = true;
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Hi'))).brightness, Brightness.dark);
  });

  testWidgets('a landscape frame turns the device, for the window and the test view', (tester) async {
    await GoldenMatrix.pumpFrame(
      tester,
      const Text('Hi'),
      variant: const GoldenVariant(
        device: GoldenDevice.androidTablet,
        brightness: Brightness.light,
        locale: Locale('en'),
        landscape: true,
      ),
    );

    expect(MediaQuery.sizeOf(tester.element(find.text('Hi'))), const Size(1280, 800));
    expect(tester.view.physicalSize, const Size(1280, 800));
  });

  testWidgets('each frame clips what is drawn past its edges, so a sliding route stays in its own cell', (
    tester,
  ) async {
    await GoldenMatrix.pumpFrame(
      tester,
      const OverflowBox(maxWidth: 2000, child: SizedBox(width: 2000, height: 10, key: Key('wide'))),
    );
    final clip = find.ancestor(of: find.byType(MaterialApp), matching: find.byType(ClipRect));

    expect(clip, findsOneWidget);
    expect(tester.getSize(clip), GoldenDevice.androidPhone.size);
    expect(
      tester.getSize(find.byKey(const Key('wide'))).width,
      2000,
      reason: 'drawn wider than the frame, then clipped',
    );
  });

  testWidgets('the frame keeps the on-screen keyboard a test opens', (tester) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);

    await GoldenMatrix.pumpFrame(tester, const Text('Hi'));

    expect(MediaQuery.viewInsetsOf(tester.element(find.text('Hi'))).bottom, 300);
  });

  goldenMatrixTest(
    'one call covers both phones, both brightnesses and both directions',
    fileName: 'matrix_phones',
    matrix: _phones,
    height: 80,
    builder: _label,
  );

  goldenMatrixTest(
    'a scenario played after its first frames, on the tablets turned to landscape',
    fileName: 'matrix_tablets_landscape',
    matrix: const GoldenMatrix(devices: GoldenDevice.tablets, locales: [Locale('en'), Locale('ur')]),
    height: 80,
    landscape: true,
    interact: (tester) async {
      expect(find.text('Active'), findsNWidgets(8));
    },
    builder: _label,
  );

  goldenMatrixTest(
    'the adaptive host draws each platform its own way, and a live theme switch lands',
    fileName: 'matrix_adaptive_switched',
    matrix: GoldenMatrix(devices: GoldenDevice.phones, host: GoldenHost.adaptive()),
    height: 80,
    switchBrightness: true,
    builder: (context) => const Center(child: Text('Active')),
  );
}
