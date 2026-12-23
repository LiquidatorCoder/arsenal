# Arsenal gallery

A runnable tour of the [arsenal](https://pub.dev/packages/arsenal) design system: every component and its states, a
live accent switcher, and two full screens (Mission Control and Operator Profile).

```bash
cd example
flutter run
```

The smallest Arsenal app:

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

Start reading at [`lib/main.dart`](lib/main.dart). The two screens ship in the package itself:
`ArExampleMissionControl` and `ArExampleOperatorProfile`.
