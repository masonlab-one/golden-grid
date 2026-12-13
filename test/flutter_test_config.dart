import 'dart:async';

import 'package:golden_grid/golden_grid.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) => GoldenMatrix.configure(testMain);
