import 'package:flutter_test/flutter_test.dart';

/// Plays a gesture or opens an overlay in a golden scenario, after its first frames.
typedef GoldenInteraction = Future<void> Function(WidgetTester tester);
