import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sunday_madness_official/core/constants/app_constants.dart';

/// Lizenzhinweise der verwendeten Open-Source-Pakete.
///
/// Baut auf Flutters [LicensePage] auf, die die Lizenztexte aus den
/// eingebundenen Paketen einsammelt — mehrere davon verlangen eine
/// Namensnennung.
class LicensesPage extends StatelessWidget {
  const LicensesPage({super.key});

  static const routeName = 'licenses';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version;

        return LicensePage(
          applicationName: AppConstants.appName,
          applicationVersion: version == null ? null : 'Version $version',
          applicationLegalese: AppConstants.appLegalese,
        );
      },
    );
  }
}
