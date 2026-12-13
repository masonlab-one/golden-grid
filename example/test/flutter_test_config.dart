import 'dart:async';

import 'package:golden_grid/golden_grid.dart';

// Every test in this package runs with CI goldens only, so the images match on any host.
Future<void> testExecutable(FutureOr<void> Function() testMain) => GoldenMatrix.configure(testMain);
