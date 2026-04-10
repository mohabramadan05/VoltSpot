import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const delegate = _AppLocalizationsDelegate();

  bool get isAr => locale.languageCode == 'ar';

  // ─── General ───────────────────────────────────────────────────────────────
  String get cancel       => isAr ? 'إلغاء'              : 'Cancel';
  String get save         => isAr ? 'حفظ'                : 'Save';
  String get appName      => 'VoltSpot';

  // ─── Bottom Navigation ─────────────────────────────────────────────────────
  String get navHome      => isAr ? 'الرئيسية'           : 'Home';
  String get navMap       => isAr ? 'الخريطة'            : 'Map';
  String get navSession   => isAr ? 'الجلسة'             : 'Session';
  String get navWallet    => isAr ? 'المحفظة'            : 'Wallet';
  String get navProfile   => isAr ? 'الملف'              : 'Profile';

  // ─── Auth – Login ──────────────────────────────────────────────────────────
  String get welcomeBack            => isAr ? 'مرحباً بعودتك'                          : 'Welcome back';
  String get signInToContinue       => isAr ? 'سجّل الدخول لمتابعة الشحن'              : 'Sign in to continue charging';
  String get emailAddress           => isAr ? 'البريد الإلكتروني'                       : 'Email address';
  String get password               => isAr ? 'كلمة المرور'                            : 'Password';
  String get forgotPassword         => isAr ? 'نسيت كلمة المرور؟'                      : 'Forgot password?';
  String get signIn                 => isAr ? 'تسجيل الدخول'                           : 'Sign In';
  String get dontHaveAccount        => isAr ? 'ليس لديك حساب؟ '                        : "Don't have an account? ";
  String get signUp                 => isAr ? 'إنشاء حساب'                             : 'Sign Up';
  String get emailRequired          => isAr ? 'البريد الإلكتروني مطلوب'                 : 'Email is required';
  String get enterValidEmail        => isAr ? 'أدخل بريداً إلكترونياً صحيحاً'           : 'Enter a valid email';
  String get passwordRequired       => isAr ? 'كلمة المرور مطلوبة'                     : 'Password is required';
  String get passwordMinLength      => isAr ? 'يجب أن تكون 6 أحرف على الأقل'           : 'Password must be at least 6 characters';
  String get incorrectCredentials   => isAr ? 'بريد إلكتروني أو كلمة مرور غير صحيحة.' : 'Incorrect email or password.';
  String get noAccountFound         => isAr ? 'لا يوجد حساب بهذا البريد الإلكتروني.'  : 'No account found with this email.';
  String get tooManyAttempts        => isAr ? 'محاولات كثيرة. حاول مرة أخرى لاحقاً.'  : 'Too many attempts. Try again later.';
  String get signInFailed           => isAr ? 'فشل تسجيل الدخول. حاول مرة أخرى.'      : 'Sign in failed. Please try again.';

  // ─── Auth – Register ───────────────────────────────────────────────────────
  String get createAccount          => isAr ? 'إنشاء حساب'                                   : 'Create Account';
  String get joinVoltSpot           => isAr ? 'انضم لـ VoltSpot وابدأ الشحن بذكاء'           : 'Join VoltSpot and start charging smarter';
  String get fullName               => isAr ? 'الاسم بالكامل'                                  : 'Full name';
  String get confirmPassword        => isAr ? 'تأكيد كلمة المرور'                              : 'Confirm password';
  String get nameRequired           => isAr ? 'الاسم مطلوب'                                    : 'Name is required';
  String get enterFullName          => isAr ? 'أدخل اسمك بالكامل'                              : 'Enter your full name';
  String get minimum6Chars          => isAr ? '6 أحرف على الأقل'                               : 'Minimum 6 characters';
  String get passwordsDoNotMatch    => isAr ? 'كلمات المرور غير متطابقة'                        : 'Passwords do not match';
  String get emailAlreadyInUse      => isAr ? 'يوجد حساب بهذا البريد الإلكتروني بالفعل.'       : 'An account with this email already exists.';
  String get passwordTooWeak        => isAr ? 'كلمة المرور ضعيفة جداً.'                        : 'Password is too weak.';
  String get registrationFailed     => isAr ? 'فشل التسجيل. حاول مرة أخرى.'                   : 'Registration failed. Please try again.';
  String get alreadyHaveAccount     => isAr ? 'لديك حساب بالفعل؟ '                             : 'Already have an account? ';

  // ─── Dashboard ─────────────────────────────────────────────────────────────
  String get driver                 => isAr ? 'سائق'             : 'Driver';
  String get goldMember             => isAr ? '⚡ عضو ذهبي'      : '⚡ Gold Member';
  String get proMember              => isAr ? '🔵 عضو برو'       : '🔵 Pro Member';
  String get freePlan               => isAr ? 'الخطة المجانية'   : 'Free Plan';
  String get noNewNotifications     => isAr ? 'لا إشعارات جديدة' : 'No new notifications';
  String get walletBalance          => isAr ? 'رصيد المحفظة'     : 'Wallet Balance';
  String get sessions               => isAr ? 'الجلسات'          : 'Sessions';
  String get totalEnergy            => isAr ? 'إجمالي الطاقة'    : 'Total Energy';
  String get activeChargingSession  => isAr ? 'جلسة شحن نشطة'   : 'Active Charging Session';
  String get myVehicles             => isAr ? 'سياراتي'          : 'My Vehicles';
  String get quickActions           => isAr ? 'إجراءات سريعة'    : 'Quick Actions';
  String get findStation            => isAr ? 'ابحث عن محطة'     : 'Find Station';
  String get mySession              => isAr ? 'جلستي'            : 'My Session';
  String get topUp                  => isAr ? 'شحن الرصيد'       : 'Top Up';
  String get recentActivity         => isAr ? 'النشاط الأخير'    : 'Recent Activity';
  String get seeAll                 => isAr ? 'عرض الكل'         : 'See All';
  String get noSessionsYet          => isAr ? 'لا جلسات بعد'     : 'No sessions yet';
  String get findStationAndStart    => isAr ? 'ابحث عن محطة وابدأ أول شحن لك' : 'Find a station and start your first charge';
  String get noVehiclePaired        => isAr ? 'لا توجد سيارة مقترنة'           : 'No Vehicle Paired';
  String get pairYourEv             => isAr ? 'اقترن بسيارتك لتتبع البطارية والمدى' : 'Pair your EV to track battery & range';
  String get pair                   => isAr ? 'اقتران'           : 'Pair';
  String get active                 => isAr ? 'نشط'              : 'Active';
  String get battery                => isAr ? 'البطارية'         : 'Battery';
  String get health                 => isAr ? 'الصحة'            : 'Health';
  String get chargingSession        => isAr ? 'جلسة الشحن'       : 'Charging Session';

  // ─── Pair Vehicle Sheet ────────────────────────────────────────────────────
  String get pairYourVehicle        => isAr ? 'اقترن بسيارتك'                            : 'Pair Your Vehicle';
  String get enterEvDetails         => isAr ? 'أدخل تفاصيل سيارتك لتتبع البطارية والمدى' : 'Enter your EV details to track battery & range';
  String get vehicleMake            => isAr ? 'الشركة'                : 'Make';
  String get vehicleModel           => isAr ? 'الموديل'               : 'Model';
  String get vehicleYear            => isAr ? 'السنة'                 : 'Year';
  String get batteryKwh             => isAr ? 'البطارية (ك.و/س)'      : 'Battery (kWh)';
  String get batteryLevelPct        => isAr ? 'مستوى البطارية (%)'     : 'Battery Level (%)';
  String get healthPct              => isAr ? 'الصحة (%)'             : 'Health (%)';
  String get pairVehicle            => isAr ? 'اقترن بالسيارة'         : 'Pair Vehicle';
  String get fillAllFields          => isAr ? 'يرجى ملء جميع الحقول بشكل صحيح.' : 'Please fill in all fields correctly.';
  String get failedToPairVehicle    => isAr ? 'فشل الاقتران بالسيارة. حاول مرة أخرى.' : 'Failed to pair vehicle. Please try again.';

  // ─── Profile ───────────────────────────────────────────────────────────────
  String get profile                => isAr ? 'الملف الشخصي'          : 'Profile';
  String get signOut                => isAr ? 'تسجيل الخروج'          : 'Sign Out';
  String get areYouSureSignOut      => isAr ? 'هل أنت متأكد من تسجيل الخروج؟' : 'Are you sure you want to sign out?';
  String get balance                => isAr ? 'الرصيد'                : 'Balance';
  String get account                => isAr ? 'الحساب'                : 'Account';
  String get editProfile            => isAr ? 'تعديل الملف الشخصي'    : 'Edit Profile';
  String get preferences            => isAr ? 'التفضيلات'             : 'Preferences';
  String get smartNotifications     => isAr ? 'الإشعارات الذكية'       : 'Smart Notifications';
  String get biometricLogin         => isAr ? 'تسجيل الدخول بالبصمة'  : 'Biometric Login';
  String get appSection             => isAr ? 'التطبيق'               : 'App';
  String get appVersion             => isAr ? 'إصدار التطبيق'         : 'App Version';
  String get language               => isAr ? 'اللغة'                 : 'Language';
  String get english                => 'English';
  String get arabic                 => 'العربية';

  // ─── Edit Profile ──────────────────────────────────────────────────────────
  String get displayName            => isAr ? 'الاسم'                                     : 'Display Name';
  String get yourName               => isAr ? 'اسمك'                                      : 'Your name';
  String get email                  => isAr ? 'البريد الإلكتروني'                           : 'Email';
  String get phoneOptional          => isAr ? 'الهاتف (اختياري)'                            : 'Phone (optional)';
  String get emailCannotBeChanged   => isAr ? 'لا يمكن تغيير البريد الإلكتروني'              : 'Email cannot be changed';
  String get saveChanges            => isAr ? 'حفظ التغييرات'                               : 'Save Changes';
  String get profileUpdated         => isAr ? 'تم تحديث الملف الشخصي'                      : 'Profile updated';
  String get failedUpdateProfile    => isAr ? 'فشل تحديث الملف الشخصي. حاول مرة أخرى.'     : 'Failed to update profile. Try again.';

  // ─── Wallet ────────────────────────────────────────────────────────────────
  String get wallet                 => isAr ? 'المحفظة'                 : 'Wallet';
  String get availableBalance       => isAr ? 'الرصيد المتاح'           : 'Available Balance';
  String get history                => isAr ? 'السجل'                   : 'History';
  String get transactionHistory     => isAr ? 'سجل المعاملات'           : 'Transaction History';
  String get topUpWallet            => isAr ? 'شحن المحفظة'             : 'Top Up Wallet';
  String get selectAmount           => isAr ? 'اختر المبلغ'             : 'Select amount';
  String get noTransactionsYet      => isAr ? 'لا معاملات بعد'          : 'No transactions yet';
  String get chargingHistoryHere    => isAr ? 'سيظهر سجل الشحن هنا'     : 'Your charging history will appear here';
  String get walletTopUp            => isAr ? 'شحن المحفظة'             : 'Wallet Top Up';
  String get topUpFailed            => isAr ? 'فشل شحن الرصيد. حاول مرة أخرى.' : 'Top up failed. Please try again.';

  // ─── Session ───────────────────────────────────────────────────────────────
  String get noActiveSession        => isAr ? 'لا توجد جلسة نشطة'                             : 'No Active Session';
  String get findVoltSpotStation    => isAr ? 'ابحث عن محطة VoltSpot وابدأ شحن سيارتك لاسلكياً.' : 'Find a VoltSpot station and start charging your EV wirelessly.';
  String get findAStation           => isAr ? 'ابحث عن محطة'           : 'Find a Station';
  String get sessionHistory         => isAr ? 'سجل الجلسات'            : 'Session History';
  String get errorLoadingSession    => isAr ? 'خطأ في تحميل الجلسة'    : 'Error loading session';
  String get stopCharging           => isAr ? 'إيقاف الشحن؟'           : 'Stop Charging?';
  String get stopSession            => isAr ? 'إيقاف الجلسة'           : 'Stop Session';
  String get batteryFullyCharged    => isAr ? 'اكتملت شحنة البطارية! انتهت الجلسة تلقائياً.' : 'Battery fully charged! Session ended automatically.';
  String get walletBalanceReached   => isAr ? 'نفد رصيد المحفظة. تم إيقاف الجلسة.'           : 'Wallet balance reached. Session stopped.';
  String get chargingSessionTitle   => isAr ? 'جلسة الشحن'             : 'Charging Session';
  String get statusCharging         => isAr ? 'جارٍ الشحن'             : 'Charging';
  String get statusPaused           => isAr ? 'متوقف مؤقتاً'           : 'Paused';
  String get statEnergy             => isAr ? 'الطاقة'                 : 'Energy';
  String get statCost               => isAr ? 'التكلفة'                : 'Cost';
  String get statElapsed            => isAr ? 'الوقت المنقضي'          : 'Elapsed';
  String get statRemaining          => isAr ? 'الوقت المتبقي'          : 'Remaining';
  String get liveData               => isAr ? 'البيانات الحية'          : 'Live Data';
  String get powerOutput            => isAr ? 'قوة الإخراج'            : 'Power output';
  String get batteryTemp            => isAr ? 'حرارة البطارية'          : 'Battery temp';
  String get estTotalInclTax        => isAr ? 'الإجمالي المتوقع (شامل الضريبة)' : 'Est. total (incl. tax)';
  String get rate                   => isAr ? 'السعر'                  : 'Rate';
  String get chargingMode           => isAr ? 'وضع الشحن'              : 'Charging Mode';
  String get modeEco                => isAr ? 'اقتصادي'                : 'Eco';
  String get modeNormal             => isAr ? 'عادي'                   : 'Normal';
  String get modeFast               => isAr ? 'سريع'                   : 'Fast';
  String get pause                  => isAr ? 'إيقاف مؤقت'             : 'Pause';
  String get resume                 => isAr ? 'استئناف'                : 'Resume';
  String get stop                   => isAr ? 'إيقاف'                  : 'Stop';
  String lowWalletBalance(String amount) =>
      isAr ? 'رصيد منخفض — EGP $amount متبقٍ' : 'Low wallet balance — EGP $amount remaining';
  String stopChargingBody(String kwh, String total, String taxPct) =>
      isAr
          ? 'لقد شحنت $kwh كيلوواط/ساعة.\nالإجمالي: EGP $total (شامل $taxPct% ضريبة)'
          : "You've charged $kwh kWh.\nTotal charge: EGP $total (incl. $taxPct% tax)";
}

// ─── Delegate ─────────────────────────────────────────────────────────────────

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
