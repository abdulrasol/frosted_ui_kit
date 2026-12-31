// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class FrostedAppLocalizationsEn extends FrostedAppLocalizations {
  FrostedAppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get signIn => 'Sign In';

  @override
  String get register => 'Register';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to access your account';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailPlaceholder => 'name@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordPlaceholder => '••••••••';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get resetToken => 'Reset Token';

  @override
  String get verifyToken => 'Verify Token';

  @override
  String get createAccount => 'Create Account';

  @override
  String get nameLabel => 'Name';

  @override
  String get namePlaceholder => 'John Doe';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get registerAccount => 'Register Account';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordSubtitle => 'Enter your reset token and new password';

  @override
  String get resetTokenLabel => 'Reset Token';

  @override
  String get resetTokenPlaceholder => 'Enter reset token';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get newPasswordPlaceholder => '••••••••';

  @override
  String get confirmNewPasswordLabel => 'Confirm New Password';

  @override
  String get confirmNewPasswordPlaceholder => '••••••••';

  @override
  String get verifyEmail => 'Verify Email';

  @override
  String get verifyEmailSubtitle =>
      'Enter the verification token sent to your email';

  @override
  String get verificationTokenLabel => 'Verification Token';

  @override
  String get verificationTokenPlaceholder => 'Enter verification token';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get enterEmailToReset =>
      'Enter your registered email address to receive password reset instructions';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 8 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get pleaseEnterName => 'Please enter your name';

  @override
  String get pleaseEnterResetToken => 'Please enter your reset token';

  @override
  String get pleaseEnterVerificationToken =>
      'Please enter your verification token';

  @override
  String get submit => 'Submit';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get asyncSaveProfile => 'Save profile automatically';

  @override
  String get asyncProfileSaved => 'Profile saved';

  @override
  String get asyncRetryRequest => 'Retry request';

  @override
  String get asyncExampleRequestRejected => 'Example request rejected';

  @override
  String get asyncTapAgainToRetry => 'Tap again to retry';

  @override
  String get manualControllerApi => 'Manual Controller API';

  @override
  String get manualControllerDescription =>
      'Use the controller only when application code must drive every state explicitly.';

  @override
  String get searchHint => 'Search';

  @override
  String get searchOpen => 'Search';

  @override
  String get searchClose => 'Close search';

  @override
  String get searchClear => 'Clear search';

  @override
  String get authTitle => 'Authentication';

  @override
  String authSignedIn(String name) {
    return 'Welcome back, $name!';
  }

  @override
  String authAccountCreated(String email) {
    return 'Account created for $email! Please verify your email.';
  }

  @override
  String authResetSent(String email) {
    return 'Password reset token sent to $email!';
  }

  @override
  String get authPasswordUpdated =>
      'Password updated successfully! You can now sign in.';

  @override
  String get authEmailVerified => 'Email verified successfully!';

  @override
  String get authNotConfigured => 'Sign-in is not available yet.';

  @override
  String get buttonLoading => 'Loading';

  @override
  String get buttonCompleted => 'Completed';

  @override
  String get buttonFailed => 'Action failed';
}
