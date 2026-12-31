import 'package:frosted_ui_kit/src/features/auth/data/models/register_request_model.dart';
import 'package:frosted_ui_kit/src/features/auth/domain/entities/auth_response_entity.dart';
import 'package:frosted_ui_kit/src/features/auth/domain/entities/user_entity.dart';
import 'package:frosted_ui_kit/src/features/auth/domain/repositories/auth_repository.dart';

/// Thrown when an authentication request is made without a backend.
class AuthNotConfiguredException implements Exception {
  /// Creates the exception.
  const AuthNotConfiguredException();

  @override
  String toString() =>
      'No AuthRepository is configured. Pass an AuthController with your own '
      'repository to AuthScreen or AuthView.';
}

/// An [AuthRepository] that refuses every request.
///
/// It is the safe fallback for screens that were not given a controller.
class UnconfiguredAuthRepository implements AuthRepository {
  /// Creates the repository.
  const UnconfiguredAuthRepository();

  @override
  Future<AuthResponseEntity> login({
    required String email,
    required String password,
  }) async => throw const AuthNotConfiguredException();

  @override
  Future<UserEntity> register(RegisterRequestModel request) async =>
      throw const AuthNotConfiguredException();

  @override
  Future<void> requestPasswordReset({required String email}) async =>
      throw const AuthNotConfiguredException();

  @override
  Future<void> confirmPasswordReset({
    required String token,
    required String password,
    required String passwordConfirm,
  }) async => throw const AuthNotConfiguredException();

  @override
  Future<void> confirmEmailVerification({required String token}) async =>
      throw const AuthNotConfiguredException();
}
