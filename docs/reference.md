# API reference

_Step 7 of 8 in the [reading order](README.md#reading-order)._

Every public type in the package and the behaviour you can rely on. The package sits on top of
[Alchemist](https://pub.dev/packages/alchemist) and `flutter_test`; import `package:golden_grid/golden_grid.dart`.

```mermaid
flowchart LR
    subgraph Pkg["golden_grid"]
        GMT["goldenMatrixTest"]
        GM["GoldenMatrix<br/>configure, variants, frame,<br/>pump, pumpFrame"]
        GV["GoldenVariant<br/>device, brightness, locale,<br/>landscape, textDirection"]
        GD["GoldenDevice<br/>androidPhone, iPhone,<br/>androidTablet, iPad"]
        GH["GoldenHost<br/>material, cupertino, adaptive"]
        OFF["OnFirstFrame"]
    end
    subgraph Alc["alchemist"]
        GT["goldenTest"]
        GTG["GoldenTestGroup / Scenario"]
        CFG["AlchemistConfig<br/>(CI goldens)"]
    end
    FT[("flutter_test<br/>WidgetTester")]

    GMT --> GT
    GMT --> GTG
    GMT --> GM
    GM --> GV
    GV --> GD
    GM --> GH
    GM --> CFG
    GM --> FT
    OFF -.->|"used inside builders"| GMT
```

## Types you use

| Type | Role |
| --- | --- |
| `goldenMatrixTest` | Declares one golden test that draws every variant of a matrix into one image. |
| `GoldenMatrix` | The matrix (devices, brightnesses, locales, host) plus static helpers: `configure`, `config`, `frame`, `pump`, `pumpFrame`. |
| `GoldenVariant` | One cell. Works out its window size, text direction and display name. |
| `GoldenDevice` | A name, a logical size and a platform. Four presets and the `phones`, `tablets` and `all` lists. |
| `GoldenHost` | Host builders: `material`, `cupertino`, `adaptive` (by device platform). |
| `GoldenHostBuilder` | `Widget Function(GoldenVariant, Widget)` for your own host. |
| `GoldenInteraction` | `Future<void> Function(WidgetTester)` run before the image. |
| `OnFirstFrame` | Runs an action (open a dialog or sheet) after the first frame. |

## Behaviour you can rely on

- **One image per component.** Every combination side by side, so a reviewer sees the RTL or dark-mode bug at once.
- **Same images on every machine.** Text is drawn as blocks (Alchemist's CI goldens), so images do not depend on
  installed fonts. Write them on Linux; macOS and Windows compare with a 1% tolerance.
- **Never hang.** Pumping uses fixed frames rather than `pumpAndSettle`, so endless animations do not block a test.
- **Your app's real shell.** The host is replaceable, so cells render with your theme, localizations and providers.

---

<!-- nav -->
- Previous: [Test in a device frame](flows/pump-frame.md)
- [Documentation home](README.md)
- Next: [Troubleshooting and FAQ](troubleshooting.md)
