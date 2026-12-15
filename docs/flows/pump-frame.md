# Test in a device frame

_Step 6 of 8 in the [reading order](../README.md#reading-order)._

`GoldenMatrix.pumpFrame(tester, child, variant:, host:)` pumps one cell for an ordinary widget test, with no image.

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
- Next: [Architecture](../architecture.md)
