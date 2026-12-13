import 'package:golden_grid/golden_grid.dart';
import 'package:golden_matrix_example/main.dart';
import 'package:material_ui/material_ui.dart';

/// Phones only, in English and Urdu, inside the app's own theme.
final matrix = GoldenMatrix(
  devices: GoldenDevice.phones,
  locales: const [Locale('en'), Locale('ur')],
  host: GoldenHost.material(
    theme: (variant) => ThemeData(colorSchemeSeed: Colors.indigo, brightness: variant.brightness),
  ),
);

void main() {
  goldenMatrixTest(
    'plan card',
    fileName: 'plan_card',
    matrix: matrix,
    height: 120,
    builder: (_) => const Center(
      child: PlanCard(name: 'Pro', price: 'PKR 2,500 / month'),
    ),
  );

  goldenMatrixTest(
    'plan card on tablets in landscape',
    fileName: 'plan_card_tablets',
    matrix: matrix.copyWith(devices: GoldenDevice.tablets),
    height: 120,
    landscape: true,
    builder: (_) => const Center(
      child: PlanCard(name: 'Pro', price: 'PKR 2,500 / month'),
    ),
  );
}
