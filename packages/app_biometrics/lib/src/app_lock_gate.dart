import 'dart:async';

import 'package:app_biometrics/src/app_lock.dart';
import 'package:app_biometrics/src/app_lock_state.dart';
import 'package:app_biometrics/src/app_lock_texts.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [child] while the app is unlocked (or the lock is off), and a lock
/// screen above it while locked. The child stays alive underneath (its state
/// is kept) but is hidden from sight, input and screen readers.
///
/// The system prompt appears by itself when the lock screen shows; the
/// button asks again after a cancel.
class AppLockGate extends StatelessWidget {
  /// Creates the gate.
  const new({
    required this.lock,
    required this.texts,
    required this.child,
    super.key,
  });

  /// The lock to follow.
  final AppLock lock;

  /// The localized lock screen text.
  final AppLockTexts texts;

  /// The app content.
  final Widget child;

  @override
  Widget build(BuildContext context) => StreamBuilder<AppLockState>(
    initialData: lock.state,
    stream: lock.states,
    builder: (context, snapshot) {
      final locked = (snapshot.data ?? lock.state) is AppLockLocked;
      return Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: locked,
            child: TickerMode(
              enabled: !locked,
              child: ExcludeSemantics(excluding: locked, child: child),
            ),
          ),
          if (locked) _LockScreen(lock: lock, texts: texts),
        ],
      );
    },
  );
}

class _LockScreen extends StatefulWidget {
  const new({required this.lock, required this.texts});

  final AppLock lock;
  final AppLockTexts texts;

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final result = await widget.lock.unlock(widget.texts.reason);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = result.isLeft();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final texts = widget.texts;
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.lock_outline,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    texts.title,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  texts.message,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                if (_failed) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      texts.failureMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _unlock,
                  child: Text(texts.unlockLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
