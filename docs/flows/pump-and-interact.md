# Pump, interact and switch brightness

_Step 5 of 8 in the [reading order](../README.md#reading-order)._

Before Alchemist renders the image, `goldenMatrixTest` runs its `pumpBeforeTest` steps on the whole group.

## Example

Three ways to get a screen into the state you want before the image: tap something, open an overlay on the first
frame, and check that a live theme switch repaints everything.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/golden_grid.dart';
import 'package:material_ui/material_ui.dart';

class Faq extends StatefulWidget {
  const Faq({super.key});

  @override
  State<Faq> createState() => _FaqState();
}

class _FaqState extends State<Faq> {
  bool open = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        title: const Text('Can I cancel any time?'),
        trailing: Icon(open ? Icons.expand_less : Icons.expand_more),
        onTap: () => setState(() => open = !open),
      ),
      if (open) const Padding(padding: EdgeInsets.all(16), child: Text('Yes. You keep access until the period ends.')),
    ],
  );
}

class DeleteDialog extends StatelessWidget {
  const DeleteDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Delete invoice?'),
    content: const Text('This cannot be undone.'),
    actions: [
      TextButton(onPressed: () {}, child: const Text('Cancel')),
      FilledButton(onPressed: () {}, child: const Text('Delete')),
    ],
  );
}

const phones = GoldenMatrix(devices: GoldenDevice.phones);

void main() {
  // 1. Tap: interact runs on the whole group after the first frames; the result is pumped again.
  goldenMatrixTest(
    'faq expanded',
    fileName: 'faq_open',
    matrix: phones,
    height: 200,
    builder: (_) => const Faq(),
    interact: (tester) => tester.tap(find.byType(ListTile).first),
  );

  // 2. An overlay: open it from the first frame, with a mounted context.
  goldenMatrixTest(
    'delete dialog',
    fileName: 'delete_dialog',
    matrix: phones,
    builder: (_) => OnFirstFrame(
      action: (context) => showDialog<void>(context: context, builder: (_) => const DeleteDialog()),
      child: const SizedBox.expand(),
    ),
  );

  // 3. A live theme change: each cell starts in the other brightness and switches before the image.
  goldenMatrixTest(
    'faq after a theme switch',
    fileName: 'faq_switched',
    matrix: phones,
    height: 200,
    switchBrightness: true,
    builder: (_) => const Faq(),
  );
}
```

## Flow

```mermaid
sequenceDiagram
    autonumber
    participant A as Alchemist
    participant G as goldenMatrixTest
    participant P as GoldenMatrix.pump
    participant W as WidgetTester
    participant S as switched (ValueNotifier)

    A->>G: pumpBeforeTest(tester)
    opt switchBrightness
        G->>S: value = false (cells start in the other brightness)
    end
    G->>P: pump(tester)
    P->>W: runAsync: wait 20 ms (images decode)
    P->>W: pump()
    P->>W: pump(400 ms)
    P->>W: runAsync: wait 20 ms (late images decode)
    P->>W: pump()
    opt interact given
        G->>W: interact(tester): tap, scroll, open a sheet
        G->>P: pump(tester)
    end
    opt switchBrightness
        G->>S: value = true (switch to the target brightness live)
        loop 4 times
            G->>W: pump(200 ms) (theme animation)
        end
        G->>P: pump(tester)
    end
    A->>A: render the image
```

## Why not `pumpAndSettle`

A loading spinner or a repeating animation never settles, so `pumpAndSettle` would time out. `pump` runs a fixed
sequence instead: real async time for image decoding, then a first frame, then 400 ms of animation, then another chance
for images that a dialog or sheet started loading.

## Opening dialogs and sheets

Wrap the cell in `OnFirstFrame`:

```dart
builder: (_) => OnFirstFrame(
  action: (context) => showDialog<void>(context: context, builder: (_) => const DeleteDialog()),
  child: const SizedBox.expand(),
),
```

`OnFirstFrame` registers a post-frame callback in `initState`, so the action runs once, after the first frame, with a
mounted context. The `pump` above then animates the dialog in.

## Switching brightness live

`switchBrightness: true` builds each cell in the opposite brightness, then flips it before the image. A widget that
caches a colour in `initState` keeps the wrong one and shows up in the golden. The four 200 ms pumps run out the
Material and Cupertino theme transition (about 200 ms) before the final pump.

---

<!-- nav -->
- Previous: [Frame one cell](frame-cell.md)
- [Documentation home](../README.md)
- Next: [Test in a device frame](pump-frame.md)
