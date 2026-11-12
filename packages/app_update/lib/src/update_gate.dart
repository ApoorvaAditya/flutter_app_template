import 'dart:async';

import 'package:app_update/src/update_checker.dart';
import 'package:app_update/src/update_texts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgrader/upgrader.dart';

/// Shows the update prompt above [child] when the store has a newer version.
///
/// `upgrader` decides *whether* to prompt (store lookup, minimum version,
/// snooze and ignore history); this widget draws the prompt with the app's
/// own `material_ui` widgets and the app's [texts], because `upgrader`'s
/// built-in dialog needs the legacy Material library.
///
/// - An optional update offers Update, Later (snoozed for the policy's
///   period) and Ignore (this version only).
/// - A required update offers only Update and cannot be dismissed.
///
/// Place it where a `Navigator` is available, e.g. in
/// `MaterialApp.router(builder: ...)`, passing the router's navigator key.
class AppUpdateGate extends StatefulWidget {
  /// Creates the gate.
  const new({
    required this.checker,
    required this.texts,
    required this.child,
    this.navigatorKey,
    super.key,
  });

  /// The started checker (`getIt<UpgraderUpdateChecker>()`).
  final UpgraderUpdateChecker checker;

  /// The localized prompt text.
  final UpdatePromptTexts texts;

  /// The app content.
  final Widget child;

  /// The navigator to show the dialog on, when the gate is above it.
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends State<AppUpdateGate> {
  StreamSubscription<UpgraderState>? _subscription;
  bool _showing = false;

  Upgrader get _upgrader => widget.checker.upgrader;

  @override
  void initState() {
    super.initState();
    _subscription = _upgrader.stateStream.listen((_) => _evaluate());
    // The checker is already started, so there may be no further event.
    WidgetsBinding.instance.addPostFrameCallback((_) => _evaluate());
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  Future<void> _evaluate() async {
    if (_showing || !mounted) return;
    if (_upgrader.state.versionInfo == null) return;
    if (!_upgrader.shouldDisplayUpgrade()) return;

    final dialogContext = widget.navigatorKey?.currentContext ?? context;
    _showing = true;
    final required = _upgrader.blocked();
    await showDialog<void>(
      context: dialogContext,
      barrierDismissible: false,
      builder: (context) => _UpdateDialog(
        texts: widget.texts,
        version: _upgrader.currentAppStoreVersion ?? '',
        required: required,
        onUpdate: widget.checker.openStore,
        onLater: () async {
          await _upgrader.saveLastAlerted();
          if (context.mounted) Navigator.of(context).pop();
        },
        onIgnore: () async {
          await _upgrader.saveIgnored();
          if (context.mounted) Navigator.of(context).pop();
        },
      ),
    );
    _showing = false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _UpdateDialog extends StatelessWidget {
  const new({
    required this.texts,
    required this.version,
    required this.required,
    required this.onUpdate,
    required this.onLater,
    required this.onIgnore,
  });

  final UpdatePromptTexts texts;
  final String version;
  final bool required;
  final Future<void> Function() onUpdate;
  final Future<void> Function() onLater;
  final Future<void> Function() onIgnore;

  @override
  Widget build(BuildContext context) => PopScope(
    // A required update cannot be backed out of.
    canPop: !required,
    child: AlertDialog(
      title: Text(texts.title),
      content: Text(texts.bodyFor(version)),
      actions: [
        if (!required) ...[
          TextButton(onPressed: onIgnore, child: Text(texts.ignoreLabel)),
          TextButton(onPressed: onLater, child: Text(texts.laterLabel)),
        ],
        FilledButton(onPressed: onUpdate, child: Text(texts.updateLabel)),
      ],
    ),
  );
}
