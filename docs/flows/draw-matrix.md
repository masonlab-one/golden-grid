# Draw a golden matrix

_Step 3 of 8 in the [reading order](../README.md#reading-order)._

`goldenMatrixTest(description, fileName:, builder:, ...)` declares one Alchemist golden test whose image holds every
variant of the matrix.

## Example

A complete test file. The first test uses the default matrix (four devices, light and dark, English and Arabic); the
second narrows it to phones in English and Urdu inside the app's theme.

```dart
import 'package:golden_grid/golden_grid.dart';
import 'package:material_ui/material_ui.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({required this.name, required this.price, super.key});

  final String name;
  final String price;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.all(16),
    child: ListTile(
      leading: Icon(Icons.workspace_premium, color: Theme.of(context).colorScheme.primary),
      title: Text(name),
      subtitle: Text(price),
      trailing: FilledButton(onPressed: () {}, child: const Text('Choose')),
    ),
  );
}

final phonesInUrdu = GoldenMatrix(
  devices: GoldenDevice.phones,
  locales: const [Locale('en'), Locale('ur')],
  host: GoldenHost.material(
    theme: (variant) => ThemeData(colorSchemeSeed: Colors.indigo, brightness: variant.brightness),
  ),
);

void main() {
  // 4 devices x 2 brightnesses x 2 locales = 16 cells in plan_card_all.png
  goldenMatrixTest(
    'plan card, default matrix',
    fileName: 'plan_card_all',
    height: 120, // crop each cell: a lone component, not a full screen
    builder: (_) => const Center(child: PlanCard(name: 'Pro', price: 'PKR 2,500 / month')),
  );

  goldenMatrixTest(
    'plan card on phones in Urdu',
    fileName: 'plan_card_ur',
    matrix: phonesInUrdu,
    height: 120,
    builder: (_) => const Center(child: PlanCard(name: 'Pro', price: 'PKR 2,500 / month')),
  );

  goldenMatrixTest(
    'plan card on tablets in landscape',
    fileName: 'plan_card_tablets',
    matrix: phonesInUrdu.copyWith(devices: GoldenDevice.tablets),
    landscape: true,
    height: 120,
    builder: (_) => const Center(child: PlanCard(name: 'Pro', price: 'PKR 2,500 / month')),
  );
}
```

`flutter test --update-goldens` writes `test/goldens/ci/plan_card_all.png` and the other two; later runs compare
against them.

## Flow

```mermaid
sequenceDiagram
    autonumber
    participant T as Test file
    participant G as goldenMatrixTest
    participant M as GoldenMatrix
    participant A as Alchemist goldenTest
    participant W as WidgetTester

    T->>G: goldenMatrixTest('plan card', fileName, builder, matrix, height, ...)
    G->>M: variants(landscape)
    M-->>G: device x brightness x locale
    G->>A: goldenTest(fileName, tags [golden], builder: GoldenTestGroup)
    A->>A: GoldenTestGroup, columns = brightnesses x locales
    loop each variant
        A->>M: frame(variant, builder, host, height, switched)
        Note right of A: one GoldenTestScenario,<br/>labelled "iPhone dark rtl"
    end
    A->>W: pump the group
    A->>G: pumpBeforeTest(tester)
    G->>W: pump, interact, switch brightness (see next page)
    A->>A: render the image
    alt --update-goldens
        A-->>T: write goldens/ci/<fileName>.png
    else
        A-->>T: compare with the committed image
    end
```

## Layout of the image

```mermaid
flowchart TB
    subgraph Row1["androidPhone"]
        A1["light ltr"] --- A2["light rtl"] --- A3["dark ltr"] --- A4["dark rtl"]
    end
    subgraph Row2["iPhone"]
        B1["light ltr"] --- B2["light rtl"] --- B3["dark ltr"] --- B4["dark rtl"]
    end
    subgraph Row3["androidTablet"]
        C1["..."]
    end
    subgraph Row4["iPad"]
        D1["..."]
    end
```

Variants are generated device first, then brightness, then locale, and the group has
`brightnesses x locales` columns, so each device is one row.

## Default matrix

| Axis | Default |
| --- | --- |
| Devices | `androidPhone` 360x780, `iPhone` 390x844, `androidTablet` 800x1280, `iPad` 820x1180 |
| Brightness | light, dark |
| Locales | `en`, `ar` (left to right, right to left) |
| Host | `GoldenHost.material()` |

Use `copyWith` or a `const GoldenMatrix(...)` to narrow it. Each extra axis value multiplies the number of cells, and
the time the test takes.

---

<!-- nav -->
- Previous: [Configure the test run](configure.md)
- [Documentation home](../README.md)
- Next: [Frame one cell](frame-cell.md)
