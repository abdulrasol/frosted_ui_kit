// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class FrostedAppLocalizationsAr extends FrostedAppLocalizations {
  FrostedAppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get signInSubtitle => 'قم بتسجيل الدخول للوصول إلى حسابك';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailPlaceholder => 'name@example.com';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordPlaceholder => '••••••••';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get resetToken => 'رمز الإعادة';

  @override
  String get verifyToken => 'رمز التحقق';

  @override
  String get createAccount => 'إنشاء حساب جديد';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get namePlaceholder => 'مثال الاسم';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get registerAccount => 'تسجيل الحساب';

  @override
  String get resetPassword => 'إعادة ضبط كلمة المرور';

  @override
  String get resetPasswordSubtitle => 'أدخل رمز الإعادة وكلمة المرور الجديدة';

  @override
  String get resetTokenLabel => 'رمز الإعادة';

  @override
  String get resetTokenPlaceholder => 'أدخل رمز الإعادة';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get newPasswordPlaceholder => '••••••••';

  @override
  String get confirmNewPasswordLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get confirmNewPasswordPlaceholder => '••••••••';

  @override
  String get verifyEmail => 'التحقق من البريد الإلكتروني';

  @override
  String get verifyEmailSubtitle =>
      'أدخل رمز التحقق المرسل إلى بريدك الإلكتروني';

  @override
  String get verificationTokenLabel => 'رمز التحقق';

  @override
  String get verificationTokenPlaceholder => 'أدخل رمز التحقق';

  @override
  String get sendResetLink => 'إرسال رابط الإعادة';

  @override
  String get enterEmailToReset =>
      'أدخل بريدك الإلكتروني المسجل لتلقي تعليمات إعادة ضبط كلمة المرور';

  @override
  String get pleaseEnterEmail => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get pleaseEnterValidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get pleaseEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get passwordMinLength => 'يجب أن لا تقل كلمة المرور عن 8 خانات';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get pleaseEnterName => 'يرجى إدخال الاسم';

  @override
  String get pleaseEnterResetToken => 'يرجى إدخال رمز الإعادة';

  @override
  String get pleaseEnterVerificationToken => 'يرجى إدخال رمز التحقق';

  @override
  String get submit => 'إرسال';

  @override
  String get confirm => 'تأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get ok => 'حسناً';

  @override
  String get asyncSaveProfile => 'حفظ الملف الشخصي تلقائياً';

  @override
  String get asyncProfileSaved => 'تم حفظ الملف الشخصي';

  @override
  String get asyncRetryRequest => 'إعادة محاولة الطلب';

  @override
  String get asyncExampleRequestRejected => 'تم رفض الطلب التجريبي';

  @override
  String get asyncTapAgainToRetry => 'اضغط مجدداً لإعادة المحاولة';

  @override
  String get manualControllerApi => 'واجهة التحكم اليدوي';

  @override
  String get manualControllerDescription =>
      'استخدم وحدة التحكم فقط عندما يحتاج التطبيق إلى إدارة كل حالة بشكل صريح.';

  @override
  String get searchHint => 'بحث';

  @override
  String get searchOpen => 'بحث';

  @override
  String get searchClose => 'إغلاق البحث';

  @override
  String get searchClear => 'مسح البحث';

  @override
  String get authTitle => 'المصادقة';

  @override
  String authSignedIn(String name) {
    return 'مرحباً بعودتك، $name!';
  }

  @override
  String authAccountCreated(String email) {
    return 'تم إنشاء حساب $email! يرجى التحقق من بريدك الإلكتروني.';
  }

  @override
  String authResetSent(String email) {
    return 'تم إرسال رمز إعادة ضبط كلمة المرور إلى $email!';
  }

  @override
  String get authPasswordUpdated =>
      'تم تحديث كلمة المرور بنجاح! يمكنك تسجيل الدخول الآن.';

  @override
  String get authEmailVerified => 'تم التحقق من البريد الإلكتروني بنجاح!';

  @override
  String get authNotConfigured => 'تسجيل الدخول غير متاح حالياً.';

  @override
  String get buttonLoading => 'جارٍ التحميل';

  @override
  String get buttonCompleted => 'اكتمل';

  @override
  String get buttonFailed => 'فشلت العملية';
}
