import 'package:flutter/material.dart';

/// Layout shared by all tool screens: scrolling content, one main action at
/// the bottom, and a progress overlay.
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.busyMessage,
    this.progress,
    this.appBarActions,
  });

  final String title;
  final List<Widget> children;

  /// Hidden when null, disabled when [onAction] is null.
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final String? busyMessage;
  final double? progress;
  final List<Widget>? appBarActions;

  @override
  Widget build(BuildContext context) {
    final busy = busyMessage != null;
    return PopScope(
      canPop: !busy,
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(title: Text(title), actions: appBarActions),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: children,
            ),
            bottomNavigationBar: actionLabel == null
                ? null
                : SafeArea(
                    minimum: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      16 + MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: FilledButton.icon(
                      onPressed: busy ? null : onAction,
                      icon: Icon(actionIcon),
                      label: Text(actionLabel!),
                    ),
                  ),
          ),
          if (busy) _BusyOverlay(message: busyMessage!, progress: progress),
        ],
      ),
    );
  }
}

class _BusyOverlay extends StatelessWidget {
  const _BusyOverlay({required this.message, this.progress});

  final String message;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.black38,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(value: progress),
                  const SizedBox(height: 20),
                  Text(
                    progress == null
                        ? message
                        : '$message ${(progress! * 100).round()}%',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
