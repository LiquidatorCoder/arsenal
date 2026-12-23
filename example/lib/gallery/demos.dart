import 'dart:async';

import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';

/// A button that goes through a whole request: idle, loading, done.
class LoadingDemo extends StatefulWidget {
  const LoadingDemo({super.key});

  @override
  State<LoadingDemo> createState() => _LoadingDemoState();
}

class _LoadingDemoState extends State<LoadingDemo> {
  bool _loading = false;
  bool _done = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _run() {
    setState(() {
      _loading = true;
      _done = false;
    });
    _timer = Timer(const Duration(milliseconds: 1500), () {
      setState(() {
        _loading = false;
        _done = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ArButton.secondary(
      label: _done ? 'Deployed' : 'Deploy',
      icon: _done ? Icons.check : Icons.upload_outlined,
      isLoading: _loading,
      onPressed: _run,
    );
  }
}

/// Selectable chips.
class ChipDemo extends StatefulWidget {
  const ChipDemo({super.key});

  @override
  State<ChipDemo> createState() => _ChipDemoState();
}

class _ChipDemoState extends State<ChipDemo> {
  final Set<String> _selected = {'Encryption'};

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: ArsenalSpacing.sm,
      children: [
        for (final name in ['Encryption', 'Surveillance', 'Firmware'])
          ArChip(
            label: name,
            selected: _selected.contains(name),
            onTap: () => setState(() {
              if (!_selected.remove(name)) _selected.add(name);
            }),
          ),
        const ArChip(label: 'Read only', icon: Icons.lock_outline),
      ],
    );
  }
}

/// A validated field and a password field.
class FieldDemo extends StatefulWidget {
  const FieldDemo({super.key});

  @override
  State<FieldDemo> createState() => _FieldDemoState();
}

class _FieldDemoState extends State<FieldDemo> {
  final TextEditingController _callsign = TextEditingController(text: 'VK');

  @override
  void dispose() {
    _callsign.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ArsenalSpacing.md,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _callsign,
          builder: (context, value, _) => ArTextField(
            label: 'Callsign',
            hint: 'VECTOR_K',
            helper: 'Visible to your squad',
            errorText: value.text.trim().length < 3 ? 'Use at least 3 characters' : null,
            controller: _callsign,
            prefixIcon: Icons.badge_outlined,
            textInputAction: TextInputAction.next,
          ),
        ),
        const ArTextField(label: 'Passkey', hint: 'Required', obscureText: true, prefixIcon: Icons.key_outlined),
      ],
    );
  }
}

/// Step indicator with controls.
class ProgressDemo extends StatefulWidget {
  const ProgressDemo({super.key});

  @override
  State<ProgressDemo> createState() => _ProgressDemoState();
}

class _ProgressDemoState extends State<ProgressDemo> {
  static const int _total = 5;
  int _current = 2;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ArProgressSteps(total: _total, current: _current),
        ),
        ArButton.ghost(label: 'Back', onPressed: _current > 0 ? () => setState(() => _current--) : null, width: 88),
        ArButton.ghost(
          label: 'Next',
          onPressed: _current < _total - 1 ? () => setState(() => _current++) : null,
          width: 88,
        ),
      ],
    );
  }
}

/// Replays the one-shot animations by rebuilding them under a new key.
class MotionDemo extends StatefulWidget {
  const MotionDemo({super.key});

  @override
  State<MotionDemo> createState() => _MotionDemoState();
}

class _MotionDemoState extends State<MotionDemo> {
  int _run = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('motion'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ArsenalSpacing.sm,
      children: [
        ArDecodeText(key: ValueKey('decode$_run'), text: 'SIGNAL ACQUIRED', style: ArsenalTypography.displayMedium),
        for (var i = 0; i < 3; i++)
          ArReveal(
            key: ValueKey('reveal$_run-$i'),
            delay: Duration(milliseconds: 50 * i),
            child: ArCard(child: Text('PACKET 0${i + 1}', style: ArsenalTypography.mono)),
          ),
        ArButton.ghost(label: 'Replay', icon: Icons.replay, onPressed: () => setState(() => _run++)),
      ],
    );
  }
}

/// Stock Material widgets picking up the Arsenal theme.
class MaterialDemo extends StatefulWidget {
  const MaterialDemo({super.key});

  @override
  State<MaterialDemo> createState() => _MaterialDemoState();
}

class _MaterialDemoState extends State<MaterialDemo> {
  bool _stealth = true;
  double _gain = 0.6;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ArsenalSpacing.sm,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Stealth mode'),
          value: _stealth,
          onChanged: (value) => setState(() => _stealth = value),
        ),
        // No side padding, so the track lines up with the gutter; the box keeps the touch height.
        SizedBox(
          height: 48,
          child: Slider(
            padding: EdgeInsets.zero,
            value: _gain,
            label: 'Gain',
            onChanged: (value) => setState(() => _gain = value),
          ),
        ),
        Row(
          spacing: ArsenalSpacing.sm,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('PURGE LOGS'),
                    content: const Text('This removes every local trace.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
                      FilledButton(onPressed: () => Navigator.pop(context), child: const Text('PURGE')),
                    ],
                  ),
                ),
                child: const Text('DIALOG'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Uplink restored'),
                    action: SnackBarAction(label: 'OK', onPressed: () {}),
                  ),
                ),
                child: const Text('SNACK BAR'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
