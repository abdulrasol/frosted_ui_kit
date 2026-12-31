import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/src/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:frosted_ui_kit/src/features/auth/data/models/register_request_model.dart';
import 'package:frosted_ui_kit/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:frosted_ui_kit/src/features/auth/data/repositories/unconfigured_auth_repository.dart';
import 'package:frosted_ui_kit/src/features/auth/domain/entities/user_entity.dart';
import 'package:frosted_ui_kit/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:frosted_ui_kit/src/utils/logger.dart';

/// Available view modes for the unified authentication page flow.
enum AuthViewMode {
  /// User sign-in mode.
  login,

  /// User account registration mode.
  register,

  /// Request password reset email mode.
  forgotPassword,

  /// Confirm password reset with token mode.
  resetPassword,

  /// Confirm email verification with token mode.
  verifyEmail,
}

/// Steps representing email verification progress during registration flow.
enum VerificationProgressStep {
  /// Initial idle state.
  idle,

  /// Verification email request submitted.
  emailSent,

  /// Verification token entered.
  tokenEntered,

  /// Email successfully verified.
  verified,
}

/// Outcomes an [AuthController] reports to the interface.
///
/// The bundled screens translate these values, so controllers never need to
/// hold localized text.
enum AuthFeedback {
  /// Sign-in succeeded. The detail is the user's name or email.
  signedIn,

  /// Registration succeeded. The detail is the account email.
  accountCreated,

  /// A password reset token was requested. The detail is the email.
  resetSent,

  /// The password was replaced.
  passwordUpdated,

  /// The email address was verified.
  emailVerified,

  /// No [AuthRepository] was supplied, so the request was refused.
  notConfigured,
}

/// Native [ChangeNotifier] controller managing state for the unified Auth page.
class AuthController extends ChangeNotifier {
  /// Authentication repository contract instance.
  final AuthRepository repository;

  /// Creates an [AuthController] with explicit repository dependency.
  AuthController({
    required this.repository,
    AuthViewMode initialMode = AuthViewMode.login,
  }) : _currentMode = initialMode;

  /// Creates a controller without a backend. Every request is refused.
  ///
  /// Until 2.2.0 this used the in-memory mock, which accepted any credentials.
  /// Supply a repository through the default constructor, or use
  /// [AuthController.demo] for examples and tests.
  @Deprecated(
    'Use AuthController(repository: ...), or AuthController.demo() in examples.',
  )
  factory AuthController.create({
    AuthViewMode initialMode = AuthViewMode.login,
  }) => AuthController.unconfigured(initialMode: initialMode);

  /// Creates a controller that refuses every request with
  /// [AuthFeedback.notConfigured].
  ///
  /// [AuthView] uses it when no controller is supplied, so a screen without a
  /// backend can never sign anyone in.
  factory AuthController.unconfigured({
    AuthViewMode initialMode = AuthViewMode.login,
  }) => AuthController(
    repository: const UnconfiguredAuthRepository(),
    initialMode: initialMode,
  );

  /// Creates a controller backed by [MockAuthRemoteDataSource].
  ///
  /// It accepts **any** credentials. Use it only in examples and tests.
  factory AuthController.demo({AuthViewMode initialMode = AuthViewMode.login}) {
    const remoteDataSource = MockAuthRemoteDataSource();
    const repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);
    return AuthController(repository: repository, initialMode: initialMode);
  }

  AuthViewMode _currentMode;

  /// Gets the currently active authentication view mode.
  AuthViewMode get currentMode => _currentMode;

  VerificationProgressStep _verificationStep = VerificationProgressStep.idle;

  /// Gets the current email verification progress step.
  VerificationProgressStep get verificationStep => _verificationStep;

  bool _isLoading = false;

  /// Indicates whether an async operation is currently executing.
  bool get isLoading => _isLoading;

  String? _errorMessage;

  /// Holds current error message string, if any.
  String? get errorMessage => _errorMessage;

  String? _successMessage;

  /// Holds current success message string in English, if any.
  ///
  /// Prefer [feedback] when showing the outcome to people, because it can be
  /// translated.
  String? get successMessage => _successMessage;

  AuthFeedback? _feedback;

  /// The latest outcome, or null while nothing has been reported and after an
  /// error that came from the repository.
  AuthFeedback? get feedback => _feedback;

  String? _feedbackDetail;

  /// Name or email that belongs to [feedback], when it has one.
  String? get feedbackDetail => _feedbackDetail;

  UserEntity? _currentUser;

  /// Holds currently authenticated user entity.
  UserEntity? get currentUser => _currentUser;

  String? _pendingEmail;

  /// Email address pending verification or password reset.
  String? get pendingEmail => _pendingEmail;

  /// Switches active authentication view mode and clears messages.
  void switchMode(AuthViewMode mode) {
    _currentMode = mode;
    _clearFeedback();
    notifyListeners();
  }

  /// Clears error and success feedback messages.
  void clearMessages() {
    _clearFeedback();
    notifyListeners();
  }

  /// Performs user sign-in authentication.
  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    AppLogger.info('AuthController.login called for email: $email');
    try {
      final response = await repository.login(email: email, password: password);
      _currentUser = response.user;
      final name = response.user.name.isNotEmpty
          ? response.user.name
          : response.user.email;
      AppLogger.success(
        'AuthController.login success for user ID: ${response.user.id}',
      );
      _succeed(AuthFeedback.signedIn, 'Welcome back, $name!', name);
      return true;
    } catch (e) {
      AppLogger.error('AuthController.login failed: $e');
      _setError(e);
      return false;
    }
  }

  /// Performs new user registration and advances to verification progress step.
  Future<bool> register(RegisterRequestModel request) async {
    _setLoading(true);
    AppLogger.info(
      'AuthController.register called for email: ${request.email}',
    );
    try {
      final user = await repository.register(request);
      _currentUser = user;
      _pendingEmail = user.email;
      _verificationStep = VerificationProgressStep.emailSent;
      _currentMode = AuthViewMode.verifyEmail;
      AppLogger.success(
        'AuthController.register success for user ID: ${user.id}',
      );
      _succeed(
        AuthFeedback.accountCreated,
        'Account created for ${user.email}! Please verify your email.',
        user.email,
      );
      return true;
    } catch (e) {
      AppLogger.error('AuthController.register failed: $e');
      _setError(e);
      return false;
    }
  }

  /// Requests a password reset email token.
  Future<bool> requestPasswordReset({required String email}) async {
    _setLoading(true);
    AppLogger.info(
      'AuthController.requestPasswordReset called for email: $email',
    );
    try {
      await repository.requestPasswordReset(email: email);
      _pendingEmail = email;
      _currentMode = AuthViewMode.resetPassword;
      AppLogger.success('AuthController.requestPasswordReset success');
      _succeed(
        AuthFeedback.resetSent,
        'Password reset token sent to $email!',
        email,
      );
      return true;
    } catch (e) {
      AppLogger.error('AuthController.requestPasswordReset failed: $e');
      _setError(e);
      return false;
    }
  }

  /// Confirms password reset with reset token and new password credentials.
  Future<bool> confirmPasswordReset({
    required String token,
    required String password,
    required String passwordConfirm,
  }) async {
    _setLoading(true);
    AppLogger.info('AuthController.confirmPasswordReset called');
    try {
      await repository.confirmPasswordReset(
        token: token,
        password: password,
        passwordConfirm: passwordConfirm,
      );
      _currentMode = AuthViewMode.login;
      AppLogger.success('AuthController.confirmPasswordReset success');
      _succeed(
        AuthFeedback.passwordUpdated,
        'Password updated successfully! You can now sign in.',
      );
      return true;
    } catch (e) {
      AppLogger.error('AuthController.confirmPasswordReset failed: $e');
      _setError(e);
      return false;
    }
  }

  /// Confirms email verification with token.
  Future<bool> confirmEmailVerification({required String token}) async {
    _setLoading(true);
    AppLogger.info('AuthController.confirmEmailVerification called');
    try {
      await repository.confirmEmailVerification(token: token);
      _verificationStep = VerificationProgressStep.verified;
      _currentMode = AuthViewMode.login;
      AppLogger.success('AuthController.confirmEmailVerification success');
      _succeed(AuthFeedback.emailVerified, 'Email verified successfully!');
      return true;
    } catch (e) {
      AppLogger.error('AuthController.confirmEmailVerification failed: $e');
      _setError(e);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _clearFeedback();
    notifyListeners();
  }

  void _clearFeedback() {
    _errorMessage = null;
    _successMessage = null;
    _feedback = null;
    _feedbackDetail = null;
  }

  /// Ends loading and reports a successful outcome in one notification.
  void _succeed(AuthFeedback feedback, String message, [String? detail]) {
    _isLoading = false;
    _clearFeedback();
    _successMessage = message;
    _feedback = feedback;
    _feedbackDetail = detail;
    notifyListeners();
  }

  void _setError(Object error) {
    _isLoading = false;
    _clearFeedback();
    if (error is AuthNotConfiguredException) {
      _feedback = AuthFeedback.notConfigured;
    }
    final str = error.toString();
    _errorMessage = str.startsWith('Exception: ') ? str.substring(11) : str;
    notifyListeners();
  }
}
