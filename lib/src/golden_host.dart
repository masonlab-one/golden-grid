import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:golden_grid/src/golden_variant.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps a scenario's widget in the app it is drawn in: its theme, locale and localizations for [variant].
typedef GoldenHostBuilder = Widget Function(GoldenVariant variant, Widget child);

/// The built-in hosts. Pass your own [GoldenHostBuilder] to draw scenarios inside your app's own shell.
abstract final class GoldenHost {
  /// A [MaterialApp] in the variant's brightness, locale and platform. [theme] builds the theme for a variant (by
  /// default a [ThemeData] of its brightness); its platform is set to the device's.
  static GoldenHostBuilder material({
    ThemeData Function(GoldenVariant variant)? theme,
    Iterable<LocalizationsDelegate<Object?>> localizationsDelegates = GlobalMaterialLocalizations.delegates,
  }) => (variant, child) {
    final data = theme?.call(variant) ?? ThemeData(brightness: variant.brightness);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: data.copyWith(platform: variant.device.platform),
      locale: variant.locale,
      supportedLocales: [variant.locale],
      localizationsDelegates: localizationsDelegates,
      // The page's own surface, so a lone component reads as it does on a screen.
      home: Material(child: child),
    );
  };

  /// A [CupertinoApp] in the variant's brightness and locale. [theme] builds the theme for a variant (by default a
  /// [CupertinoThemeData] of its brightness).
  static GoldenHostBuilder cupertino({
    CupertinoThemeData Function(GoldenVariant variant)? theme,
    Iterable<LocalizationsDelegate<Object?>> localizationsDelegates = GlobalCupertinoLocalizations.delegates,
  }) => (variant, child) {
    final data = theme?.call(variant) ?? CupertinoThemeData(brightness: variant.brightness);
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: data,
      locale: variant.locale,
      supportedLocales: [variant.locale],
      localizationsDelegates: localizationsDelegates,
      // The page's own background, resolved for the brightness.
      home: Builder(
        builder: (context) => ColoredBox(color: CupertinoTheme.of(context).scaffoldBackgroundColor, child: child),
      ),
    );
  };

  /// [cupertino] for Apple devices and [material] for the rest, as an adaptive app draws each platform.
  static GoldenHostBuilder adaptive({GoldenHostBuilder? material, GoldenHostBuilder? cupertino}) {
    final forMaterial = material ?? GoldenHost.material();
    final forCupertino = cupertino ?? GoldenHost.cupertino();
    return (variant, child) => switch (variant.device.platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => forCupertino(variant, child),
      _ => forMaterial(variant, child),
    };
  }
}
