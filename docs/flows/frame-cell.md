# Frame one cell

_Step 4 of 8 in the [reading order](../README.md#reading-order)._

`GoldenMatrix.frame(variant:, builder:, host:, height:, switched:)` builds the widget tree for one cell. Both
`goldenMatrixTest` and `pumpFrame` use it.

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
