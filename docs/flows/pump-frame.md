# Test in a device frame

_Step 6 of 8 in the [reading order](../README.md#reading-order)._

`GoldenMatrix.pumpFrame(tester, child, variant:, host:)` pumps one cell for an ordinary widget test, with no image.

## Example

A plain widget test (no image) that checks a layout on a real device size, right to left, in dark mode.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/golden_grid.dart';
import 'package:material_ui/material_ui.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Icon(Icons.arrow_back),
      Expanded(child: Text('انوائس', textAlign: TextAlign.start)),
      Icon(Icons.more_vert),
    ],
  );
}

void main() {
  testWidgets('back arrow sits on the right in Urdu', (tester) async {
    await GoldenMatrix.pumpFrame(
      tester,
      const Header(),
      variant: const GoldenVariant(device: GoldenDevice.iPhone, brightness: Brightness.dark, locale: Locale('ur')),
    );

    final back = tester.getCenter(find.byIcon(Icons.arrow_back));
    final menu = tester.getCenter(find.byIcon(Icons.more_vert));
    expect(back.dx, greaterThan(menu.dx)); // RTL: the first child is on the right
    expect(tester.view.physicalSize, const Size(390, 844));
  });

  testWidgets('tablet landscape gets the wide window', (tester) async {
    const variant = GoldenVariant(
      device: GoldenDevice.iPad,
      brightness: Brightness.light,
      locale: Locale('en'),
      landscape: true,
    );
    await GoldenMatrix.pumpFrame(tester, Builder(builder: (context) => Text('${MediaQuery.sizeOf(context).width}')), variant: variant);
    expect(find.text('1180.0'), findsOneWidget);
  });
}
```

## Flow

```mermaid
sequenceDiagram
    autonumber
    participant T as testWidgets
    participant M as GoldenMatrix.pumpFrame
    participant V as tester.view
    participant W as WidgetTester

    T->>M: pumpFrame(tester, PlanCard(...), variant: androidPhone dark ur)
    M->>V: physicalSize = variant window, devicePixelRatio = 1
    M->>T: addTearDown(view.reset)
    M->>W: pumpWidget(frame(variant, host, child))
    M->>W: GoldenMatrix.pump(tester)
    T->>W: expect(find.text('Choose'), findsOneWidget)
```

The test window is resized to the device, so layout code that reads the view (not only `MediaQuery`) sees the right
size. The view is reset when the test ends.

The default variant is `androidPhone`, light, `en`. Pass a variant to test the narrow phone in Urdu, the tablet in
landscape, and so on, with the same host your goldens use.

---

<!-- nav -->
- Previous: [Pump, interact and switch brightness](pump-and-interact.md)
- [Documentation home](../README.md)
- Next: [API reference](../reference.md)
