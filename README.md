<h1 align="center">Arsenal ⚡</h1>

<p align="center">A cyberpunk-inspired Flutter design system. 🌃</p>

<p align="center">
  Accessible components, motion, theme and bundled display fonts in one drop-in
  package, so you can ship sharp-cornered, neon-accent UI without rolling your
  own tokens, fonts or scaffolding.
</p>

<p align="center">
  <a href="https://pub.dev/packages/arsenal"><img src="https://img.shields.io/pub/v/arsenal.svg?label=pub&color=blue" alt="pub version" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Platform-Flutter-blue.svg?logo=flutter" alt="Platform Flutter" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-BSD--3-orange.svg" alt="License BSD-3" /></a>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/LiquidatorCoder/arsenal/main/screenshots/gallery-top.png?v=3" alt="Gallery — typography and buttons" width="220" />
  <img src="https://raw.githubusercontent.com/LiquidatorCoder/arsenal/main/screenshots/gallery-bottom.png?v=3" alt="Gallery — chips, avatar, progress, sheet" width="220" />
  <img src="https://raw.githubusercontent.com/LiquidatorCoder/arsenal/main/screenshots/bottom-sheet.png?v=3" alt="Bottom sheet" width="220" />
</p>
<p align="center">
  <img src="https://raw.githubusercontent.com/LiquidatorCoder/arsenal/main/screenshots/mission-control.png?v=3" alt="Mission Control example screen" width="330" />
  <img src="https://raw.githubusercontent.com/LiquidatorCoder/arsenal/main/screenshots/operator-profile.png?v=3" alt="Operator Profile example screen" width="330" />
</p>

## 🚀 Quick start

```yaml
dependencies:
  arsenal: ^0.2.0
```

```dart
import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    theme: arsenalTheme(),
    home: ArScaffold(
      appBar: const ArAppBar(title: 'Mission control'),
      child: Center(
        child: ArButton.primary(label: 'Engage', onPressed: () {}),
      ),
    ),
  ),
);
```

The fonts are bundled and registered for you. Needs Flutter 3.32 or newer.

## 📦 What's inside

| Component | What it is for |
|---|---|
| `ArScaffold` | Screen root: glow, corner brackets, app bar, body, pinned bottom bar, nav bar |
| `ArAppBar` | Uppercase title, back button, action, optional row below |
| `ArBottomNav` | Tabs with a sliding accent indicator |
| `ArBottomSheet` | Modal sheet that handles the keyboard and tall content |
| `ArButton` | `primary`, `secondary` and `ghost`, with icon, loading and disabled states |
| `ArCard` | Surface panel with an optional accent edge and tap |
| `ArTextField` | Labelled input with helper, error and password support |
| `ArChip` | Filter and selection chips |
| `ArTag` | Status badges |
| `ArAvatar` | Image, initials or icon in an accent ring |
| `ArProgressSteps` | Step indicator |
| `ArReveal` | One-shot entrance, easy to stagger |
| `ArDecodeText` | One-shot glyph-decode headline |
| `ArPressable` | Tap, hover, focus, keyboard and semantics for your own widgets |

**Tokens:** `ArsenalColors`, `ArsenalSpacing`, `ArsenalTypography`, `ArsenalMotion`.

**Fonts:** Big Shoulders Display, Rajdhani, JetBrains Mono.

## 🎨 Make it yours

One accent rebrands every component, and Material widgets follow. Readable text on the accent and the background glow
are derived for you:

```dart
MaterialApp(theme: arsenalTheme(accent: const Color(0xFF00E5FF)));
```

Read the brand colours in your own widgets with `ArsenalTheme.of(context).accent`.

Build a custom control on `ArPressable` and it gets hover, focus ring, keyboard activation and semantics:

```dart
ArPressable(
  semanticLabel: 'Open vault',
  onPressed: openVault,
  child: const VaultTile(),
);
```

## 🎬 Motion

Entrances are one-shot, state changes can be interrupted, and everything goes still when the user asks for reduced
motion.

```dart
ArDecodeText(text: 'ACCESS GRANTED', style: ArsenalTypography.hero);

ArReveal(delay: const Duration(milliseconds: 60), child: const MissionCard());
```

## ♿ Accessibility

- Text on Arsenal surfaces and accent fills meets WCAG AA contrast with the stock accent.
- Controls have 44 px tap targets, labels, states and a visible keyboard focus ring.
- Layouts are tested at 320 px width and 2.0 text scale.

## 📱 Example

A runnable gallery with every component, two full screens and a live accent switcher lives in
[`example/`](./example):

```bash
cd example
flutter run
```

## 📄 License

BSD 3-Clause. The bundled fonts are under the SIL Open Font License 1.1. See [LICENSE](./LICENSE).
