import 'package:sunday_madness_official/core/constants/legal_info.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Sunday Madness';

  static String get appLegalese =>
      '© ${LegalInfo.copyrightYear} ${LegalInfo.providerName}';

  static const String appTagline =
      'Dein Wochenende. Dein Match. Deine Community.';
}
