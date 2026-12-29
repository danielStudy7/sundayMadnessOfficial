import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/shared/widgets/app_page_header.dart';

/// Seitenrahmen innerhalb der Liga-Navigation: Titel, Aktionen, Inhalt.
class LeaguePageLayout extends StatelessWidget {
  const LeaguePageLayout({
    required this.title,
    required this.body,
    this.actions = const [],
    this.leading,
    this.tabs,
    this.floatingActionButton,
    this.maxWidth = AppBreakpoints.leagueContentMax,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? leading;
  final Widget? tabs;
  final Widget? floatingActionButton;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = AppBreakpoints.pagePadding(constraints.maxWidth);
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(padding, 8, padding, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppPageHeader(
                        title: title,
                        actions: actions,
                        leading: leading,
                      ),
                      ?tabs,
                      Expanded(child: body),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
