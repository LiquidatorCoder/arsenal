You are building a new UI flow using the **Arsenal design system** — a cyberpunk / tech-noir aesthetic for Flutter. The user's request follows this message. Implement it fully.

---

## Arsenal Design System Reference

### Single import
```dart
import 'package:arsenal/arsenal.dart';
```

---

### Colors — `ArsenalColors`
| Token | Hex | Use |
|---|---|---|
| `background` | `#000000` | Page background (AMOLED) |
| `surface` | `#111111` | Cards, containers |
| `surfaceVariant` | `#1C1C1C` | Elevated surfaces, input fields |
| `accent` | `#FC0053` | Brand red — CTAs, active states, highlights |
| `accentStrong` | `#E6004C` | Accent fill under white text (AA contrast) |
| `onAccent` | `#FFFFFF` | Text and icons on an accent fill |
| `accentDim` | `#FC0053` 20% | Selection overlays, glows |
| `onBackground` | `#F0F0F0` | Primary text |
| `onSurface` | `#CCCCCC` | Secondary text on cards |
| `muted` | `#8C8C8C` | Captions, placeholders, inactive labels |
| `inactive` | `#4A4A4A` | Non-text inactive marks (upcoming steps, handles). Never text |
| `border` | `#2A2A2A` | Dividers, card outlines |
| `error` | `#FF4444` | Error states |
| `success` / `warning` / `info` | `#00E676` / `#FF9800` / `#00BCD4` | Status |
| `scrim` | `#000000` 60% | Image overlays for legibility |
| `gradientCenter` | `#2B0017` | Radial background glow (used by ArScaffold) |

In widgets, read the brand colours (`accent`, `accentStrong`, `onAccent`, `glow`) from `ArsenalTheme.of(context)` so a
rebrand through `arsenalTheme(accent: ...)` reaches them.

Use `.withValues(alpha: x)` for opacity, **never** `.withOpacity()`.

---

### Typography — `ArsenalTypography`
All styles default to `color: ArsenalColors.onBackground`. Override with `.copyWith(color: ...)`.

| Style | Font | Size | Weight | Use |
|---|---|---|---|---|
| `hero` | BigShouldersDisplay | 48 | 800 | Screen hero titles — always UPPERCASE |
| `displayLarge` | BigShouldersDisplay | 40 | 800 | Major section headers — UPPERCASE |
| `displayMedium` | BigShouldersDisplay | 32 | 800 | Section headers |
| `subheadingLarge` | Rajdhani | 24 | 600 | Subheadings |
| `subheadingMedium` | Rajdhani | 18 | 600 | Card titles |
| `body` | Rajdhani | 16 | 500 | Body copy |
| `bodySmall` | Rajdhani | 14 | 500 | Secondary body |
| `buttonLabel` | Rajdhani | 14 | 700 | Button text — always UPPERCASE |
| `labelEmphasis` | Rajdhani | 13 | 700 | UI emphasis labels |
| `label` | Rajdhani | 12 | 600 | Standard UI labels |
| `monoHighlight` | JetBrainsMono | 13 | 700 | Step counters, status chips, codes — UPPERCASE |
| `mono` | JetBrainsMono | 12 | 400 | Timestamps, secondary technical text |

---

### Spacing — `ArsenalSpacing`
```
xs=4  sm=8  md=16  lg=24  xl=32  xxl=48  xxxl=64
iconSm=16  iconMd=24  iconLg=32
avatarSm=32  avatarMd=48  avatarLg=64
buttonHeight=52  chipHeight=32  appBarHeight=52  navHeight=64  minTapTarget=44
```
**Zero border radius everywhere.** Arsenal is strictly sharp-cornered. Never use `BorderRadius`. Never use `RoundedRectangleBorder`. Never use `CircleBorder` except on `ArAvatar`.

---

### Components

#### `ArScaffold` — root of every Arsenal screen
```dart
ArScaffold(
  child: ...,                                          // required — main body content
  bottomBar: ...,                                      // optional — pinned above safe-area bottom
  padding: const EdgeInsets.all(ArsenalSpacing.md),   // default 16px all sides
  gradient: true,                                      // default — radial crimson-to-black bg
  showCornerBrackets: true,                            // default — ⌐ top-left, ¬ bottom-right
)
```
Keeps the app theme when it is an Arsenal theme, otherwise applies `arsenalDarkTheme`. **Every Arsenal page must use `ArScaffold` as its root.**
Set `gradient: false` for full-screen media or custom backgrounds.

#### `ArButton` — three variants
```dart
ArButton.primary(label: 'CONFIRM', onPressed: () {})
ArButton.secondary(label: 'SKIP', onPressed: () {})
ArButton.ghost(label: 'CANCEL', onPressed: () {})

// Optional params (all variants):
width: double.infinity   // full-width
isLoading: true          // shows spinner
isDisabled: true         // dimmed, non-interactive (a null onPressed does the same)
icon: Icons.bolt         // leading icon
```
- Labels are auto-uppercased internally.
- At least `ArsenalSpacing.buttonHeight` (52px) tall; grows with the text scale.

#### `ArProgressSteps` — onboarding / step indicator
```dart
ArProgressSteps(total: 4, current: 0)  // 0-indexed
```
Active step expands (accent), completed steps are tinted, upcoming ones are outlined. Animated.

#### `ArChip` — filter / selection chip
```dart
ArChip(label: 'Dark', selected: true, onTap: () {})
```
Sharp rectangle. Selected: accent fill. Unselected: surface + border.

#### `ArAvatar` — user avatar
```dart
ArAvatar(imageUrl: user.photoUrl, initials: 'AB', size: 48)
```
Circular with accent border ring. Falls back to initials, then person icon.

#### `ArTag` — status / category badge
```dart
ArTag(label: 'RECOMMENDED')
ArTag(label: 'NEW', color: ArsenalColors.error)
```
Sharp rectangle, JetBrainsMono, uppercase. Tinted fill + border at the given color.

#### `ArBottomSheet` — modal bottom sheet
```dart
ArBottomSheet.show(context,
  title: 'Choose Style',   // optional header
  child: ...,
)
```
Sharp corners, surface background, drag handle, close button beside the title. Lifts above the keyboard. The child is in a
scroll view; pass `scrollable: false` for a child that scrolls itself.

#### `ArCard`, `ArTextField`
```dart
ArCard(accentEdge: ArsenalColors.info, onTap: () {}, child: ...)
ArTextField(label: 'Codename', hint: 'VECTOR_K', errorText: error, onChanged: ...)
```
Use these instead of hand-built containers and raw `TextField`s.

#### Motion: `ArsenalMotion`, `ArReveal`, `ArDecodeText`
```dart
ArReveal(delay: const Duration(milliseconds: 60), child: ...)   // one-shot entrance
ArDecodeText(text: 'VECTOR_K', style: ArsenalTypography.hero)         // at most one per screen
AnimatedContainer(duration: ArsenalMotion.resolve(context, ArsenalMotion.fast), curve: ArsenalMotion.easeOut)
```
Always pass durations through `ArsenalMotion.resolve` (reduced motion). Nothing decorative loops.

#### `ArPressable` — base of every custom control
Never use a raw `GestureDetector` for a control: `ArPressable` adds hover, focus ring, keyboard and semantics.

---

### Aesthetic Rules (must follow strictly)

1. **Background is always `ArsenalColors.background` (`#000000`)** — set via `ArScaffold`, never override it.
2. **No rounded corners anywhere** — `BoxDecoration` never has `borderRadius`. Containers are rectangular.
3. **Accent (`#FC0053`) is used sparingly** — only on active/primary elements, CTAs, highlights. Not on body text.
4. **Text hierarchy**: hero/display for titles (BigShouldersDisplay), Rajdhani for all UI copy, JetBrainsMono only for technical/status text.
5. **Dividers and borders** use `ArsenalColors.border` (`#2A2A2A`) at 1px.
6. **No `@injectable`, `@freezed`, `@RoutePage`** in Arsenal files — pure Flutter/Dart only.
7. **Isolation**: Arsenal source files import only the Flutter SDK and each other (`package:arsenal/...`). They do not depend on any consumer-app code.

---

### Common Patterns

**Full-screen page with header:**
```dart
ArScaffold(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('TITLE', style: ArsenalTypography.hero),
      const SizedBox(height: ArsenalSpacing.sm),
      Text('Subtitle copy', style: ArsenalTypography.body.copyWith(color: ArsenalColors.muted)),
      ...
    ],
  ),
)
```

**Page with pinned bottom actions:**
```dart
ArScaffold(
  bottomBar: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ArButton.primary(label: 'CONTINUE', onPressed: onNext, width: double.infinity),
      const SizedBox(height: ArsenalSpacing.sm),
      ArButton.ghost(label: 'SKIP', onPressed: onSkip, width: double.infinity),
    ],
  ),
  child: ...,
)
```

**Surface card:**
```dart
Container(
  padding: const EdgeInsets.all(ArsenalSpacing.md),
  decoration: const BoxDecoration(
    color: ArsenalColors.surface,
    border: Border(bottom: BorderSide(color: ArsenalColors.border)),
  ),
  child: ...,
)
```

**Accent divider / separator:**
```dart
Container(height: 1, color: ArsenalColors.accent)   // accent rule
Container(height: 1, color: ArsenalColors.border)   // standard divider
```

**Chip row (horizontal filter bar):**
```dart
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  padding: const EdgeInsets.symmetric(horizontal: ArsenalSpacing.md),
  child: Row(
    children: ['All', 'Dark', 'Minimal'].map((label) =>
      Padding(
        padding: const EdgeInsets.only(right: ArsenalSpacing.sm),
        child: ArChip(label: label, selected: label == selected, onTap: () {}),
      ),
    ).toList(),
  ),
)
```

**Onboarding step layout:**
```dart
ArScaffold(
  bottomBar: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ArProgressSteps(total: 4, current: step),
      const SizedBox(height: ArsenalSpacing.lg),
      ArButton.primary(label: 'CONTINUE', onPressed: onNext, width: double.infinity),
      const SizedBox(height: ArsenalSpacing.sm),
      ArButton.ghost(label: 'SKIP', onPressed: onSkip, width: double.infinity),
    ],
  ),
  child: /* screen content */,
)
```

---

### File placement
New Arsenal flows live at:
```
lib/features/<feature_name>/views/pages/<screen_name>_page.dart
lib/features/<feature_name>/views/widgets/<widget_name>.dart
```

No code generation needed. Do not add `@RoutePage()` annotations unless the user explicitly asks to wire up routing.

---

### Golden tests
Every component has a committed PNG snapshot in `test/goldens/`.
After modifying any Arsenal source file, the pre-commit hook auto-regenerates and stages the affected PNGs. To regenerate manually:
```bash
make update-goldens   # smart — only changed components
make verify-goldens   # confirm all goldens match current renders
```

---

Now implement the user's request below, following all rules above exactly.

$ARGUMENTS
