import 'dart:async';

import 'package:app_biometrics/src/app_lock_state.dart';
import 'package:app_biometrics/src/biometric_authenticator.dart';
import 'package:app_biometrics/src/biometric_types.dart';
import 'package:app_biometrics/src/lock_policy.dart';
import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';

/// DI name of the lock's own store.
const String appLockStorage = 'biometrics_app_lock';

/// Locks the app's content behind biometrics or the device passcode. Never
/// throws.
abstract interface class AppLock {
  /// The current state.
  AppLockState get state;

  /// Every change of [state].
  Stream<AppLockState> get states;

  /// Turns the lock on. The user must authenticate first, so enabling it can
  /// never lock out someone who cannot pass; fails with `notAvailable` on a
  /// device without secure authentication.
  Future<Either<AuthFailure, Unit>> enable(AuthReason reason);

  /// Turns the lock off. The user must authenticate first.
  Future<Either<AuthFailure, Unit>> disable(AuthReason reason);

  /// Unlocks a locked app after the user authenticates.
  Future<Either<AuthFailure, Unit>> unlock(AuthReason reason);
}

/// [AppLock] that locks again once the app was in the background for the
/// policy's grace period.
///
/// Typestate: obtained only through [start], so the saved on/off choice is
/// already known. A locked app starts locked.
@Singleton(as: AppLock)
final class BiometricAppLock implements AppLock {
  new _(
    this._storage,
    this._authenticator,
    this._logger,
    this._policy,
    this._now,
    this._state,
  );

  /// Reads the saved choice and starts watching the app lifecycle.
  @factoryMethod
  @preResolve
  static Future<BiometricAppLock> start(
    @Named(appLockStorage) KeyValueStorage storage,
    BiometricAuthenticator authenticator,
    AppLifecycle lifecycle,
    AppLogger logger,
    LockPolicy policy,
  ) => startWith(
    storage,
    authenticator,
    lifecycle,
    logger,
    policy,
    now: DateTime.now,
  );

  /// [start] with an explicit clock (tests).
  @visibleForTesting
  static Future<BiometricAppLock> startWith(
    KeyValueStorage storage,
    BiometricAuthenticator authenticator,
    AppLifecycle lifecycle,
    AppLogger logger,
    LockPolicy policy, {
    required DateTime Function() now,
  }) async {
    // If the saved choice cannot be read, the lock is treated as off: being
    // unable to open the app is worse than missing an optional lock.
    var enabled = false;
    try {
      enabled = (await storage.read(_enabledKey)).isSome();
    } on Object catch (error, stackTrace) {
      logger.error(
        'Could not read the app lock setting',
        error: error,
        stackTrace: stackTrace,
      );
    }
    final lock = BiometricAppLock._(
      storage,
      authenticator,
      logger,
      policy,
      now,
      enabled ? const AppLockState.locked() : const AppLockState.disabled(),
    );
    lock._subscription = lifecycle.changes.listen(lock._onLifecycle);
    return lock;
  }

  static const String _enabledKey = 'enabled';

  final KeyValueStorage _storage;
  final BiometricAuthenticator _authenticator;
  final AppLogger _logger;
  final LockPolicy _policy;
  final DateTime Function() _now;
  final StreamController<AppLockState> _controller =
      StreamController<AppLockState>.broadcast();
  late final StreamSubscription<AppLifecycleStatus> _subscription;

  AppLockState _state;
  DateTime? _backgroundedAt;
  bool _authenticating = false;

  @override
  AppLockState get state => _state;

  @override
  Stream<AppLockState> get states => _controller.stream;

  void _set(AppLockState next) {
    if (next == _state) return;
    _state = next;
    _controller.add(next);
  }

  void _onLifecycle(AppLifecycleStatus status) {
    // The system prompt itself backgrounds the app on some platforms.
    if (_authenticating) return;
    switch (status) {
      case AppLifecycleStatus.paused || AppLifecycleStatus.hidden:
        _backgroundedAt ??= _now();
      case AppLifecycleStatus.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        if (since != null &&
            _state is AppLockUnlocked &&
            _now().difference(since) >= _policy.gracePeriod) {
          _set(const AppLockState.locked());
        }
      case AppLifecycleStatus.inactive || AppLifecycleStatus.detached:
        break;
    }
  }

  Future<Either<AuthFailure, Unit>> _authenticate(AuthReason reason) async {
    _authenticating = true;
    try {
      return await _authenticator.authenticate(reason);
    } finally {
      _authenticating = false;
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> enable(AuthReason reason) async {
    if (_state is! AppLockDisabled) return right(unit);
    if (await _authenticator.availability() ==
        BiometricAvailability.unavailable) {
      return left(const AuthFailure.notAvailable());
    }
    final result = await _authenticate(reason);
    if (result.isLeft()) return result;
    try {
      await _storage.write(_enabledKey, 'true');
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not save the app lock setting',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const AuthFailure.failed());
    }
    _set(const AppLockState.unlocked());
    return right(unit);
  }

  @override
  Future<Either<AuthFailure, Unit>> disable(AuthReason reason) async {
    if (_state is AppLockDisabled) return right(unit);
    final result = await _authenticate(reason);
    if (result.isLeft()) return result;
    try {
      await _storage.delete(_enabledKey);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not save the app lock setting',
        error: error,
        stackTrace: stackTrace,
      );
      return left(const AuthFailure.failed());
    }
    _set(const AppLockState.disabled());
    return right(unit);
  }

  @override
  Future<Either<AuthFailure, Unit>> unlock(AuthReason reason) async {
    if (_state is! AppLockLocked) return right(unit);
    final result = await _authenticate(reason);
    if (result.isRight()) _set(const AppLockState.unlocked());
    return result;
  }

  /// Stops watching the app lifecycle.
  Future<void> dispose() async {
    await _subscription.cancel();
    await _controller.close();
  }
}
