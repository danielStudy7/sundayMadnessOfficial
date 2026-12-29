import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/shared/widgets/hub_header.dart';

/// Rahmen für Start, Ligen und andere Seiten ohne Liga-Navigation.
class HubPageLayout extends StatelessWidget {
  const HubPageLayout({
    required this.body,
    this.leading,
    this.floatingActionButton,
    this.maxWidth = AppBreakpoints.hubContentMax,
    super.key,
  });

  final Widget body;
  final Widget? leading;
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
                      HubHeader(leading: leading),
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
