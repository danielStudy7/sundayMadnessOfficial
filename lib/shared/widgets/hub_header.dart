import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/constants/app_constants.dart';
import 'package:sunday_madness_official/core/theme.dart';
import 'package:sunday_madness_official/shared/widgets/account_avatar_button.dart';

/// Kopfzeile außerhalb einer Liga: Wortmarke und Konto.
class HubHeader extends StatelessWidget {
  const HubHeader({this.leading, super.key});

  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(
            child: Text(
              AppConstants.appName,
              style: AppTypography.pageTitle(context).copyWith(fontSize: 28),
            ),
          ),
          const AccountAvatarButton(),
        ],
      ),
    );
  }
}
