## 0.2.0

A full review of the package: every component is now accessible, keyboard-ready, theme-aware and animated, and five
building blocks are new. All existing constructor calls still compile.

**New**

- `ArCard`: surface panel with an optional accent edge and tap handling.
- `ArTextField`: labelled input with helper, error and show/hide password support.
- `ArReveal`: one-shot entrance (fade and rise) that can be staggered.
- `ArDecodeText`: one-shot glyph-decode headline that never shifts layout and reads as plain text to screen readers.
- `ArPressable`: the tap, hover, focus, keyboard and semantics primitive behind every control, for your own widgets.
- `arsenalTheme({accent, onAccent, glow})` rebrands every component. `ArsenalTheme` now carries the brand colours.
- `ArsenalMotion`: shared durations and curves, with a reduced-motion helper.
- Material widgets (buttons, inputs, dialogs, snack bars, switches, sliders, tabs, menus) pick up the Arsenal look.
- New options: `icon` on buttons, chips and tags; `loadingLabel` on `ArButton`; `activeIcon` on `ArNavItem`; `image`,
  `color` and `initialsColor` on `ArAvatar`; `color` on `ArProgressSteps`; `onBack` on `ArAppBar`; `scrollable`,
  `isDismissible`, `enableDrag`, `useRootNavigator` and `showCloseButton` on `ArBottomSheet.show`;
  `resizeToAvoidBottomInset` on `ArScaffold`; `semanticLabel` throughout.
- Colour tokens `accentStrong`, `onAccent`, `inactive`, `success`, `warning` and `info`.

**Changed: check these when upgrading**

- Requires Flutter 3.32 or newer. The old `>=3.19.0` constraint was wrong: 0.1.x already needed Dart 3.8.
- `ArButton` with a null `onPressed` now looks and behaves disabled.
- `ArChip` hugs its label instead of stretching inside a `Wrap` or `Column`. Interactive chips reserve a 44 px tall tap
  target; pass `tapTargetSize: MaterialTapTargetSize.shrinkWrap` for the old size.
- `ArBottomSheet` puts its child in a scroll view and shows a close button next to the title. Pass `scrollable: false`
  for a child that scrolls itself or needs a bounded height.
- `ArScaffold` and `ArBottomSheet` keep your theme when it is an Arsenal theme instead of replacing it.
- Colours: `muted` is lighter, white-on-accent fills use the slightly deeper `accentStrong`, the background glow is darker
  and sits at the top, and disabled buttons are neutral grey. Text on Arsenal surfaces now meets WCAG AA contrast.
- `arsenalDarkTheme` maps the whole Material `textTheme` to the Arsenal type scale, so plain `Text` can change size.
- `ArProgressSteps` tints completed steps, outlines upcoming ones and no longer adds a gap after the last one. `current`
  equal to or above `total` means every step is complete.
- The `ArScaffold` corner brackets frame the body instead of sitting under the notch, and the keyboard covers `navBar`
  instead of pushing it up.
- `ArBottomSheet` titles use the display face and are shown uppercase.
- `ArAvatar.imageUrl` accepts only `http` and `https` (on the web also `blob`, `data` and relative URLs). Use `image` for
  anything else. `initials` shows at most three characters.

**Fixed**

- `ArAppBar`: the action sits at the right edge, asymmetric `padding` is honoured, and the back button has a 44 px target,
  a label, and respects `PopScope`. The title's text scale is capped so it stays readable.
- `ArAvatar`: network images are decoded near display size instead of full resolution, malformed URLs fall back safely, and
  initials scale with `size`.
- `ArBottomSheet`: the keyboard no longer covers content and tall content no longer overflows.
- `ArChip`: no more width jump when toggled.
- `ArScaffold`: status-bar icons are light on the black background.
- Text no longer clips or overflows at large text scales or on 320 px screens.
- All motion respects the platform's reduced-motion setting.
- The font licences (SIL OFL 1.1) now ship with the package and appear in Flutter's licence page.
- The README quick start compiles.

**Package**

- Smaller archive: tests, goldens and repository tooling are no longer published.
- CI runs with a read-only token and pinned actions, and checks the minimum supported Flutter version.

## 0.1.2

- README: cache-bust screenshot URLs (`?v=2`) so pub.dev's external-images proxy fetches fresh — earlier versions had a stale 404 cached.

## 0.1.1

- Drop `cached_network_image` dep — `ArAvatar` now uses Flutter's built-in `Image.network`. Makes the package WASM-compatible and removes a transitive plugin footprint.
- Add pub.dev `screenshots` carousel.
- README: switch image embeds to markdown syntax so they render on pub.dev.
- README: use absolute GitHub raw URLs for screenshots.

## 0.1.0+1

- README: use absolute GitHub raw URLs for screenshots so they render on pub.dev.

## 0.1.0

- Initial release of the Arsenal cyberpunk design system for Flutter.
- Components: AR app bar, avatar, bottom nav, bottom sheet, button, chip, progress steps, scaffold, tag.
- Theme, colors, spacing, typography (BigShouldersDisplay / Rajdhani / JetBrainsMono).
- Bundled fonts auto-registered via `package: 'arsenal'`.
- Example app demoing every component plus mission-control / operator-profile screens.
