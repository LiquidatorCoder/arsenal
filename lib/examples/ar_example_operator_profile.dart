import 'dart:async';

import 'package:arsenal/arsenal.dart';
import 'package:arsenal/examples/example_section.dart';
import 'package:arsenal/examples/example_stat.dart';
import 'package:flutter/material.dart';

const List<String> _specialisations = ['Encryption', 'Surveillance', 'Neural Ops', 'Firmware'];

enum _Recruitment { idle, pending, recruited }

/// Cyberpunk operative dossier: decoding name, toggleable specialisations, recruit and message actions.
class ArExampleOperatorProfile extends StatefulWidget {
  /// Creates the dossier. Pass [navBar] to host it inside an app's own navigation.
  const ArExampleOperatorProfile({super.key, this.navBar});

  /// Navigation bar shown below the actions.
  final ArBottomNav? navBar;

  @override
  State<ArExampleOperatorProfile> createState() => _ArExampleOperatorProfileState();
}

class _ArExampleOperatorProfileState extends State<ArExampleOperatorProfile> {
  final Set<String> _selected = {_specialisations.first};
  _Recruitment _recruitment = _Recruitment.idle;
  Timer? _request;

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  void _recruit() {
    setState(() => _recruitment = _Recruitment.pending);
    // Stands in for a network call.
    _request = Timer(const Duration(milliseconds: 1200), () {
      setState(() => _recruitment = _Recruitment.recruited);
    });
  }

  Future<void> _message() async {
    final sent = await ArBottomSheet.show<bool>(context, title: 'Message VECTOR_K', child: const _Composer());
    if (sent != true || !mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('Message sent to VECTOR_K')));
  }

  Widget _actions(BuildContext context) {
    // The finished state is still a live button: tap it to undo.
    final recruit = _recruitment == _Recruitment.recruited
        ? ArButton.secondary(
            label: 'Recruited',
            icon: Icons.check,
            onPressed: () => setState(() => _recruitment = _Recruitment.idle),
          )
        : ArButton.primary(
            label: 'Recruit',
            isLoading: _recruitment == _Recruitment.pending,
            onPressed: _recruitment == _Recruitment.idle ? _recruit : null,
          );
    final message = ArButton.secondary(label: 'Message', onPressed: _message);

    // Side by side leaves too little room for large text.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ArsenalSpacing.sm,
        children: [recruit, message],
      );
    }
    return Row(
      spacing: ArsenalSpacing.sm,
      children: [
        Expanded(child: recruit),
        Expanded(child: message),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = ArsenalTheme.of(context).accent;

    return ArScaffold(
      appBar: const ArAppBar(
        title: 'Dossier',
        showBackButton: false,
        action: ArTag(label: 'Online', color: ArsenalColors.success),
      ),
      navBar: widget.navBar,
      bottomBar: _actions(context),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: ArsenalSpacing.md),

            // ── Hero identity ──────────────────────────────────────────────
            const Center(
              child: ArAvatar(initials: 'VK', size: ArsenalSpacing.avatarLg),
            ),
            const SizedBox(height: ArsenalSpacing.md),
            // A callsign must not break mid-word at large text sizes.
            const Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ArDecodeText(text: 'VECTOR_K', style: ArsenalTypography.displayLarge, seed: 7),
              ),
            ),
            const SizedBox(height: ArsenalSpacing.xs),
            Text(
              'SIGNAL ARCHITECT // SECTOR 7',
              textAlign: TextAlign.center,
              style: ArsenalTypography.mono.copyWith(color: ArsenalColors.muted),
            ),
            const SizedBox(height: ArsenalSpacing.md),

            // ── Tags ───────────────────────────────────────────────────────
            const Wrap(
              spacing: ArsenalSpacing.sm,
              runSpacing: ArsenalSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                ArTag(label: 'Level 42'),
                ArTag(label: 'Crypto', color: ArsenalColors.info),
                ArTag(label: 'Netrunner', color: ArsenalColors.warning),
              ],
            ),
            const SizedBox(height: ArsenalSpacing.lg),

            // ── Stats ──────────────────────────────────────────────────────
            const ExampleSectionHeading('SYSTEM STATS'),
            const SizedBox(height: ArsenalSpacing.sm),
            const ArCard(
              padding: EdgeInsets.zero,
              child: ExampleStatStrip(
                stats: [
                  ExampleStat(label: 'UPLINK', value: '98.2%', color: ArsenalColors.onBackground),
                  ExampleStat(label: 'OPS', value: '1,247', color: ArsenalColors.onBackground),
                  ExampleStat(label: 'RANK', value: '#003', color: ArsenalColors.onBackground),
                ],
              ),
            ),
            const SizedBox(height: ArsenalSpacing.lg),

            // ── Clearance progress ─────────────────────────────────────────
            const ExampleSectionHeading('CLEARANCE PROGRESS'),
            const SizedBox(height: ArsenalSpacing.sm),
            ArCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('STEP 3 OF 5', style: ArsenalTypography.monoHighlight.copyWith(color: accent)),
                  const SizedBox(height: ArsenalSpacing.sm),
                  const ArProgressSteps(total: 5, current: 2),
                  const SizedBox(height: ArsenalSpacing.sm),
                  Text(
                    'Complete neural-link certification to advance.',
                    style: ArsenalTypography.bodySmall.copyWith(color: ArsenalColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ArsenalSpacing.lg),

            // ── Specialisations ────────────────────────────────────────────
            const ExampleSectionHeading('SPECIALIZATIONS'),
            const SizedBox(height: ArsenalSpacing.xs),
            Wrap(
              spacing: ArsenalSpacing.sm,
              children: [
                for (final name in _specialisations)
                  ArChip(
                    label: name,
                    selected: _selected.contains(name),
                    onTap: () => setState(() {
                      if (!_selected.remove(name)) _selected.add(name);
                    }),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer();

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ArsenalSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ArTextField(
            label: 'Message',
            hint: 'Encrypted channel',
            controller: _text,
            autofocus: true,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: ArsenalSpacing.md),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _text,
            builder: (context, value, _) => ArButton.primary(
              label: 'Send',
              icon: Icons.send,
              onPressed: value.text.trim().isEmpty ? null : () => Navigator.pop(context, true),
            ),
          ),
        ],
      ),
    );
  }
}
