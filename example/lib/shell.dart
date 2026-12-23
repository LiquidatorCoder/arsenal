import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';

import 'gallery/gallery_page.dart';

/// Real tabs: each is built on first visit, then kept alive with its scroll position.
class Shell extends StatefulWidget {
  const Shell({super.key, required this.accent, required this.onAccentChanged});

  final Color accent;
  final ValueChanged<Color> onAccentChanged;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;
  final Set<int> _visited = {0};

  void _show(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _index = index;
      _visited.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Every tab hosts the same bar in its own scaffold, so there is never a second one.
    final navBar = ArBottomNav(
      activeIndex: _index,
      items: [
        ArNavItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view, label: 'Gallery', onTap: () => _show(0)),
        ArNavItem(icon: Icons.radar_outlined, label: 'Missions', onTap: () => _show(1)),
        ArNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Operator', onTap: () => _show(2)),
      ],
    );
    final tabs = <Widget Function()>[
      () => GalleryPage(navBar: navBar, accent: widget.accent, onAccentChanged: widget.onAccentChanged),
      () => ArExampleMissionControl(navBar: navBar),
      () => ArExampleOperatorProfile(navBar: navBar),
    ];

    return IndexedStack(
      index: _index,
      sizing: StackFit.expand,
      children: [
        for (var i = 0; i < tabs.length; i++)
          if (_visited.contains(i))
            TickerMode(
              enabled: i == _index,
              child: ExcludeFocus(excluding: i != _index, child: tabs[i]()),
            )
          else
            const SizedBox.shrink(),
      ],
    );
  }
}
