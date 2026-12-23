import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';

import 'shell.dart';

void main() => runApp(const ArsenalExampleApp());

class ArsenalExampleApp extends StatefulWidget {
  const ArsenalExampleApp({super.key});

  @override
  State<ArsenalExampleApp> createState() => _ArsenalExampleAppState();
}

class _ArsenalExampleAppState extends State<ArsenalExampleApp> {
  Color _accent = ArsenalColors.accent;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arsenal',
      debugShowCheckedModeBanner: false,
      theme: arsenalTheme(accent: _accent),
      home: Shell(accent: _accent, onAccentChanged: (accent) => setState(() => _accent = accent)),
    );
  }
}
