import 'package:arsenal/arsenal.dart';
import 'package:arsenal/examples/example_section.dart';
import 'package:arsenal/examples/example_stat.dart';
import 'package:flutter/material.dart';

enum _Status {
  active('In progress', ArsenalColors.info),
  critical('Critical', ArsenalColors.error),
  queued('Queued', ArsenalColors.warning),
  completed('Completed', ArsenalColors.success),
  failed('Failed', ArsenalColors.error);

  const _Status(this.label, this.color);

  final String label;
  final Color color;

  bool get isActive => this == active || this == critical;

  /// The primary action offered in the briefing.
  String get action => switch (this) {
    active || critical => 'Mark complete',
    queued => 'Deploy team',
    failed => 'Retry mission',
    completed => 'Close briefing',
  };

  _Status get next => switch (this) {
    active || critical || completed => completed,
    queued || failed => active,
  };
}

enum _Filter {
  all('All'),
  active('Active'),
  completed('Completed'),
  failed('Failed');

  const _Filter(this.label);

  final String label;

  bool accepts(_Status status) => switch (this) {
    all => true,
    active => status.isActive,
    completed => status == _Status.completed,
    failed => status == _Status.failed,
  };
}

@immutable
class _Mission {
  const _Mission(this.codename, this.agent, this.status, this.brief, this.sector, this.step, this.steps);

  final String codename;
  final String agent;
  final _Status status;
  final String brief;
  final String sector;
  final int step;
  final int steps;

  /// The step shown: none for a queued mission, every one for a completed mission.
  int get progress => switch (status) {
    _Status.queued => -1,
    _Status.completed => steps,
    _ => step,
  };

  _Mission advance() => _Mission(codename, agent, status.next, brief, sector, step, steps);
}

const List<_Mission> _initialMissions = [
  _Mission(
    'GHOST PROTOCOL',
    'NX',
    _Status.active,
    'Infiltrate node cluster 9-Alpha. Extract firmware keys.',
    '9-A',
    2,
    4,
  ),
  _Mission('RED SPARK', 'AK', _Status.critical, 'Emergency patch for compromised relay station.', '2-C', 3, 5),
  _Mission('IRON VEIL', 'RZ', _Status.queued, 'Deploy counter-surveillance net across sectors 4-7.', '4-7', 0, 3),
  _Mission('BLUE STATIC', 'JD', _Status.queued, 'Map the dead zones along the northern uplink.', '1-N', 0, 4),
  _Mission('COLD RELAY', 'MV', _Status.completed, 'Rotate signing keys on the backup relay.', '6-B', 2, 3),
  _Mission('NIGHT ANCHOR', 'NX', _Status.completed, 'Harden the dock gateway against replay.', '3-D', 3, 4),
  _Mission('DEAD DROP', 'AK', _Status.completed, 'Recover the cold-storage ledger from node 5.', '5-E', 1, 2),
];

const List<(IconData, String)> _sections = [
  (Icons.radar_outlined, 'Ops'),
  (Icons.hub_outlined, 'Network'),
  (Icons.upload_outlined, 'Deploy'),
  (Icons.person_outline, 'Agent'),
];

/// Command-centre operations dashboard: live filters, mission cards with briefing sheets and derived stats.
class ArExampleMissionControl extends StatefulWidget {
  /// Creates the dashboard. Pass [navBar] to host it inside an app's own navigation.
  const ArExampleMissionControl({super.key, this.navBar});

  /// Replaces the example's own navigation bar.
  final ArBottomNav? navBar;

  @override
  State<ArExampleMissionControl> createState() => _ArExampleMissionControlState();
}

class _ArExampleMissionControlState extends State<ArExampleMissionControl> {
  List<_Mission> _missions = _initialMissions;
  _Filter _filter = _Filter.all;
  int _section = 0;
  // The entrance plays once; later filter changes cross-fade instead.
  bool _settled = false;

  void _select(_Filter filter) {
    setState(() {
      _filter = filter;
      _settled = true;
    });
  }

  Future<void> _openBriefing(_Mission mission) async {
    final confirmed = await ArBottomSheet.show<bool>(context, title: mission.codename, child: _Briefing(mission));
    if (confirmed != true || !mounted) return;
    setState(() {
      _missions = [for (final m in _missions) m.codename == mission.codename ? m.advance() : m];
    });
  }

  Widget _reveal(int order, Widget child) {
    if (_settled) return child;
    return ArReveal(
      delay: Duration(milliseconds: 40 * order),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final onOps = _section == 0;

    return ArScaffold(
      padding: EdgeInsets.zero,
      appBar: ArAppBar(
        title: onOps ? 'Operations' : _sections[_section].$2,
        showBackButton: false,
        action: const ArTag(label: 'Live'),
        bottom: onOps
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: ArsenalSpacing.md, vertical: ArsenalSpacing.xs),
                child: Row(
                  spacing: ArsenalSpacing.sm,
                  children: [
                    for (final filter in _Filter.values)
                      ArChip(label: filter.label, selected: filter == _filter, onTap: () => _select(filter)),
                  ],
                ),
              )
            : null,
      ),
      navBar:
          widget.navBar ??
          ArBottomNav(
            activeIndex: _section,
            items: [
              for (var i = 0; i < _sections.length; i++)
                ArNavItem(icon: _sections[i].$1, label: _sections[i].$2, onTap: () => setState(() => _section = i)),
            ],
          ),
      child: onOps ? _operations(context) : _offline(),
    );
  }

  Widget _offline() {
    return _EmptyState(
      icon: _sections[_section].$1,
      title: 'CHANNEL OFFLINE',
      detail: 'Only Operations is wired in this demo.',
      actionLabel: 'Back to operations',
      onAction: () => setState(() => _section = 0),
    );
  }

  Widget _operations(BuildContext context) {
    final shown = [
      for (final m in _missions)
        if (_filter.accepts(m.status)) m,
    ];
    int count(bool Function(_Status) test) => _missions.where((m) => test(m.status)).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(ArsenalSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _reveal(
            0,
            ArCard(
              padding: EdgeInsets.zero,
              child: ExampleStatStrip(
                stats: [
                  ExampleStat(
                    label: 'ACTIVE',
                    value: '${count((s) => s.isActive)}',
                    color: ArsenalTheme.of(context).accent,
                  ),
                  ExampleStat(
                    label: 'QUEUED',
                    value: '${count((s) => s == _Status.queued)}',
                    color: ArsenalColors.onBackground,
                  ),
                  ExampleStat(
                    label: 'DONE',
                    value: '${count((s) => s == _Status.completed)}',
                    color: ArsenalColors.onBackground,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: ArsenalSpacing.lg),
          _reveal(1, const ExampleSectionHeading('MISSION LOG')),
          const SizedBox(height: ArsenalSpacing.sm),
          AnimatedSwitcher(
            duration: ArsenalMotion.resolve(context, ArsenalMotion.standard),
            switchInCurve: ArsenalMotion.easeOut,
            layoutBuilder: (current, previous) =>
                Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
            child: Column(
              key: ValueKey(_filter),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ArsenalSpacing.sm,
              children: [
                if (shown.isEmpty)
                  _EmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    title: 'NO ${_filter.label.toUpperCase()} MISSIONS',
                    detail: 'Nothing matches this filter.',
                    actionLabel: 'Clear filter',
                    onAction: () => _select(_Filter.all),
                  ),
                for (var i = 0; i < shown.length; i++)
                  _reveal(i + 2, _MissionCard(mission: shown[i], onTap: () => _openBriefing(shown[i]))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Private helpers ─────────────────────────────────────────────────────────

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission, required this.onTap});

  final _Mission mission;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ArCard(
      accentEdge: mission.status.color,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Neutral, so the status colour is the only colour on the card.
              ArAvatar(
                initials: mission.agent,
                size: ArsenalSpacing.avatarSm,
                color: ArsenalColors.inactive,
                initialsColor: ArsenalColors.onSurface,
              ),
              const SizedBox(width: ArsenalSpacing.sm),
              Expanded(
                // Drops the tag to its own line when the codename needs the width.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: ArsenalSpacing.sm,
                  runSpacing: ArsenalSpacing.xs,
                  children: [
                    Text(mission.codename, style: ArsenalTypography.subheadingMedium),
                    ArTag(label: mission.status.label, color: mission.status.color),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: ArsenalSpacing.sm),
          Text(mission.brief, style: ArsenalTypography.bodySmall.copyWith(color: ArsenalColors.muted)),
          const SizedBox(height: ArsenalSpacing.sm),
          ArProgressSteps(total: mission.steps, current: mission.progress, color: mission.status.color),
        ],
      ),
    );
  }
}

class _Briefing extends StatelessWidget {
  const _Briefing(this.mission);

  final _Mission mission;

  @override
  Widget build(BuildContext context) {
    final meta = ArsenalTypography.mono.copyWith(color: ArsenalColors.muted);

    return Padding(
      padding: const EdgeInsets.all(ArsenalSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: ArsenalSpacing.md,
            runSpacing: ArsenalSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ArTag(label: mission.status.label, color: mission.status.color),
              Text('LEAD ${mission.agent}', style: meta),
              Text('SECTOR ${mission.sector}', style: meta),
              Text('STEP ${(mission.progress + 1).clamp(0, mission.steps)}/${mission.steps}', style: meta),
            ],
          ),
          const SizedBox(height: ArsenalSpacing.md),
          Text(mission.brief, style: ArsenalTypography.body),
          const SizedBox(height: ArsenalSpacing.md),
          ArProgressSteps(total: mission.steps, current: mission.progress, color: mission.status.color),
          const SizedBox(height: ArsenalSpacing.lg),
          ArButton.primary(label: mission.status.action, onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: ArsenalSpacing.md, vertical: ArsenalSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: ArsenalSpacing.iconLg, color: ArsenalColors.muted),
            const SizedBox(height: ArsenalSpacing.md),
            Text(title, style: ArsenalTypography.subheadingMedium, textAlign: TextAlign.center),
            const SizedBox(height: ArsenalSpacing.xs),
            Text(
              detail,
              style: ArsenalTypography.bodySmall.copyWith(color: ArsenalColors.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ArsenalSpacing.md),
            // Hugs its label instead of filling the column.
            IntrinsicWidth(
              child: ArButton.secondary(label: actionLabel, onPressed: onAction),
            ),
          ],
        ),
      ),
    );
  }
}
