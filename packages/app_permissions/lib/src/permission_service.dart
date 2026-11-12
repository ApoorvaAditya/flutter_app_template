import 'package:app_permissions/src/permission_types.dart';
import 'package:fpdart/fpdart.dart';

/// Reads and requests runtime permissions. Never throws.
abstract interface class PermissionService {
  /// The current outcome for [permission], without asking.
  Future<Either<PermissionFailure, PermissionOutcome>> status(
    AppPermission permission,
  );

  /// Asks for [permission] (the system dialog appears at most once per
  /// install on most platforms) and returns the outcome.
  Future<Either<PermissionFailure, PermissionOutcome>> request(
    AppPermission permission,
  );

  /// Opens this app's page in the system settings. `true` if it opened.
  Future<Either<PermissionFailure, bool>> openSettings();
}
