import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of FrostedAppLocalizations
/// returned by `FrostedAppLocalizations.of(context)`.
///
/// Applications need to include `FrostedAppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'arb/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: FrostedAppLocalizations.localizationsDelegates,
///   supportedLocales: FrostedAppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the FrostedAppLocalizations.supportedLocales
/// property.
abstract class FrostedAppLocalizations {
  FrostedAppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static FrostedAppLocalizations? of(BuildContext context) {
    return Localizations.of<FrostedAppLocalizations>(
      context,
      FrostedAppLocalizations,
    );
  }

  static const LocalizationsDelegate<FrostedAppLocalizations> delegate =
      _FrostedAppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your account'**
  String get signInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailPlaceholder;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordPlaceholder;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @resetToken.
  ///
  /// In en, this message translates to:
  /// **'Reset Token'**
  String get resetToken;

  /// No description provided for @verifyToken.
  ///
  /// In en, this message translates to:
  /// **'Verify Token'**
  String get verifyToken;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @namePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'John Doe'**
  String get namePlaceholder;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @registerAccount.
  ///
  /// In en, this message translates to:
  /// **'Register Account'**
  String get registerAccount;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your reset token and new password'**
  String get resetPasswordSubtitle;

  /// No description provided for @resetTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset Token'**
  String get resetTokenLabel;

  /// No description provided for @resetTokenPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter reset token'**
  String get resetTokenPlaceholder;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get newPasswordPlaceholder;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPasswordLabel;

  /// No description provided for @confirmNewPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get confirmNewPasswordPlaceholder;

  /// No description provided for @verifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmail;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification token sent to your email'**
  String get verifyEmailSubtitle;

  /// No description provided for @verificationTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Token'**
  String get verificationTokenLabel;

  /// No description provided for @verificationTokenPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter verification token'**
  String get verificationTokenPlaceholder;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @enterEmailToReset.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address to receive password reset instructions'**
  String get enterEmailToReset;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterName;

  /// No description provided for @pleaseEnterResetToken.
  ///
  /// In en, this message translates to:
  /// **'Please enter your reset token'**
  String get pleaseEnterResetToken;

  /// No description provided for @pleaseEnterVerificationToken.
  ///
  /// In en, this message translates to:
  /// **'Please enter your verification token'**
  String get pleaseEnterVerificationToken;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @asyncSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile automatically'**
  String get asyncSaveProfile;

  /// No description provided for @asyncProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get asyncProfileSaved;

  /// No description provided for @asyncRetryRequest.
  ///
  /// In en, this message translates to:
  /// **'Retry request'**
  String get asyncRetryRequest;

  /// No description provided for @asyncExampleRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Example request rejected'**
  String get asyncExampleRequestRejected;

  /// No description provided for @asyncTapAgainToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap again to retry'**
  String get asyncTapAgainToRetry;

  /// No description provided for @manualControllerApi.
  ///
  /// In en, this message translates to:
  /// **'Manual Controller API'**
  String get manualControllerApi;

  /// No description provided for @manualControllerDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the controller only when application code must drive every state explicitly.'**
  String get manualControllerDescription;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @searchOpen.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchOpen;

  /// No description provided for @searchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get searchClose;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @authTitle.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get authTitle;

  /// No description provided for @authSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String authSignedIn(String name);

  /// No description provided for @authAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created for {email}! Please verify your email.'**
  String authAccountCreated(String email);

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset token sent to {email}!'**
  String authResetSent(String email);

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully! You can now sign in.'**
  String get authPasswordUpdated;

  /// No description provided for @authEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified successfully!'**
  String get authEmailVerified;

  /// No description provided for @authNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not available yet.'**
  String get authNotConfigured;

  /// No description provided for @buttonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get buttonLoading;

  /// No description provided for @buttonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get buttonCompleted;

  /// No description provided for @buttonFailed.
  ///
  /// In en, this message translates to:
  /// **'Action failed'**
  String get buttonFailed;
}

class _FrostedAppLocalizationsDelegate
    extends LocalizationsDelegate<FrostedAppLocalizations> {
  const _FrostedAppLocalizationsDelegate();

  @override
  Future<FrostedAppLocalizations> load(Locale locale) {
    return SynchronousFuture<FrostedAppLocalizations>(
      lookupFrostedAppLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_FrostedAppLocalizationsDelegate old) => false;
}

FrostedAppLocalizations lookupFrostedAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return FrostedAppLocalizationsAr();
    case 'en':
      return FrostedAppLocalizationsEn();
  }

  throw FlutterError(
    'FrostedAppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
