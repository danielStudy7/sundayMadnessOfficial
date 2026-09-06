import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Dezenter Hinweis auf die Macher, für den unteren Rand von Hub-Seiten.
class AppCreditsFooter extends StatefulWidget {
  const AppCreditsFooter({super.key});

  static const keklordLine = 'Keklord: Datenpfleger und Ideengeber';
  static const dannoLine = 'Danno: AI Entwickler';

  @override
  State<AppCreditsFooter> createState() => _AppCreditsFooterState();
}

class _AppCreditsFooterState extends State<AppCreditsFooter> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.outline,
      height: 1.5,
      letterSpacing: 0.15,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: FutureBuilder<PackageInfo>(
        future: _packageInfo,
        builder: (context, snapshot) {
          final version = snapshot.data?.version;
          final buffer = StringBuffer()
            ..writeln(AppCreditsFooter.keklordLine)
            ..write(AppCreditsFooter.dannoLine);
          if (version != null && version.isNotEmpty) {
            buffer.write('\nv$version');
          }
          return Text(
            buffer.toString(),
            textAlign: TextAlign.center,
            style: style,
          );
        },
      ),
    );
  }
}
