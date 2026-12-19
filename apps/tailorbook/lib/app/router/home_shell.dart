import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// The app frame: bottom navigation on phones, a side rail on tablets and
/// desktop. Destinations come from the modules, so this file never changes
/// when features are added.
class HomeShell extends StatelessWidget {
  const new({required this.shell, required this.destinations, super.key});

  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  void _select(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    if (context.windowSize.isCompact) {
      return Scaffold(
        body: StatusBarScrim(key: ValueKey(shell.currentIndex), child: shell),
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label(context),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _select,
            labelType: NavigationRailLabelType.all,
            destinations: [
              for (final d in destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: Text(d.label(context)),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: shell),
        ],
      ),
    );
  }
}

/// Tab pages draw edge to edge (the home hero sits behind the status bar).
/// Once a page scrolls, this fades in a surface strip behind the status bar
/// so list content never runs under the clock and battery icons.
class StatusBarScrim extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<StatusBarScrim> createState() => _StatusBarScrimState();
}

class _StatusBarScrimState extends State<StatusBarScrim> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      final scrolled = n.metrics.pixels > Space.sm;
      if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final colors = context.colors;
    final dark = colors.brightness == Brightness.dark;
    final content = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.child,
    );
    return Stack(
      children: [
        if (_scrolled)
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: content,
          )
        else
          content,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _scrolled ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: ColoredBox(color: colors.surface),
            ),
          ),
        ),
      ],
    );
  }
}
