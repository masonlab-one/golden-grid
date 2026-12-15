# Frame one cell

_Step 4 of 8 in the [reading order](../README.md#reading-order)._

`GoldenMatrix.frame(variant:, builder:, host:, height:, switched:)` builds the widget tree for one cell. Both
`goldenMatrixTest` and `pumpFrame` use it.

## Example

A host of your own: the app's providers and theme around every cell, Cupertino on Apple devices, and the same cell
reused outside a golden test.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/golden_grid.dart';
import 'package:material_ui/material_ui.dart';

/// Stand-in for your app's dependency scope (Provider, Riverpod, an InheritedWidget...).
class AppScope extends InheritedWidget {
  const AppScope({required this.currency, required super.child, super.key});

  final String currency;

  static AppScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope oldWidget) => currency != oldWidget.currency;
}

class PriceTag extends StatelessWidget {
  const PriceTag({super.key});

  @override
  Widget build(BuildContext context) => Center(child: Text('${AppScope.of(context).currency} 2,500'));
}

// Your own GoldenHostBuilder: any widget tree that ends in the child.
GoldenHostBuilder appHost() => GoldenHost.adaptive(
  material: (variant, child) => AppScope(
    currency: variant.locale.languageCode == 'ur' ? 'روپے' : 'PKR',
    child: GoldenHost.material(
      theme: (v) => ThemeData(colorSchemeSeed: Colors.teal, brightness: v.brightness),
    )(variant, child),
  ),
  cupertino: (variant, child) => AppScope(
    currency: 'PKR',
    child: GoldenHost.cupertino()(variant, child),
  ),
);

void main() {
  goldenMatrixTest(
    'price tag in the app shell',
    fileName: 'price_tag',
    matrix: GoldenMatrix(locales: const [Locale('en'), Locale('ur')], host: appHost()),
    height: 80,
    builder: (_) => const PriceTag(),
  );

  // The same cell, built by hand, for a widget test or a component catalogue.
  testWidgets('one cell', (tester) async {
    const variant = GoldenVariant(device: GoldenDevice.iPhone, brightness: Brightness.dark, locale: Locale('en'));
    await tester.pumpWidget(GoldenMatrix.frame(variant: variant, host: appHost(), height: 80, builder: (_) => const PriceTag()));
    expect(find.text('PKR 2,500'), findsOneWidget);
    expect(variant.textDirection, TextDirection.ltr);
  });
}
```

## Tree

```mermaid
flowchart TD
    MQ["MediaQuery<br/>size = device window (flipped if landscape)<br/>platformBrightness = variant brightness<br/>padding and viewPadding = zero"]
    MQ --> CR["ClipRect"]
    CR --> SB["SizedBox<br/>width = window width<br/>height = height option, else window height"]
    SB --> H["host(variant, child)<br/>e.g. MaterialApp(theme, locale, delegates)"]
    H --> HOME["home: Material (or Cupertino background)"]
    HOME --> B["Builder(builder): your widget"]
```

## Variant details

```mermaid
flowchart LR
    V["GoldenVariant"] --> W["window: device.size,<br/>flipped when landscape"]
    V --> D["textDirection: rtl when<br/>Bidi.isRtlLanguage(locale)"]
    V --> N["name: 'device brightness ltr/rtl'"]
```

Text direction is not forced by the frame. The host app sets `locale` and the localization delegates, and
`Directionality` follows from them, exactly as in the real app. Any right-to-left language (Arabic, Urdu, Hebrew,
Persian, Pashto, Sindhi) draws right to left.

## Hosts

| Builder | What it wraps the cell in |
| --- | --- |
| `GoldenHost.material(theme:, localizationsDelegates:)` | `MaterialApp` with your theme for the variant (default `ThemeData(brightness)`), the device's platform set on the theme, the variant's locale, and `home: Material(child)`. |
| `GoldenHost.cupertino(theme:, localizationsDelegates:)` | `CupertinoApp` with a theme for the brightness and the scaffold background colour. |
| `GoldenHost.adaptive(material:, cupertino:)` | Cupertino on iOS and macOS devices, Material otherwise. |
| your `GoldenHostBuilder` | Anything: providers, routers, your own localizations. |

The debug banner is always off. Setting the theme's platform from the device makes platform-adaptive widgets (switches,
scroll physics, back buttons) draw as they would on that device.

## Cropping

`height` crops each cell. Use it for a lone component (a card, a list tile) so the image is not mostly empty; leave it
out for full screens.

---

<!-- nav -->
- Previous: [Draw a golden matrix](draw-matrix.md)
- [Documentation home](../README.md)
- Next: [Pump, interact and switch brightness](pump-and-interact.md)
