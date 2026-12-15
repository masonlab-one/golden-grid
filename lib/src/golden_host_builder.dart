import 'package:flutter/widgets.dart';
import 'package:golden_grid/src/golden_variant.dart';

/// Wraps a scenario's widget in the app it is drawn in: its theme, locale and localizations for [variant].
typedef GoldenHostBuilder = Widget Function(GoldenVariant variant, Widget child);
