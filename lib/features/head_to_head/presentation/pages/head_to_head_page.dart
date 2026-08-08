import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_manager.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/providers/head_to_head_providers.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/widgets/head_to_head_comparison_card.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/widgets/head_to_head_empty_state.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/widgets/head_to_head_error_view.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/widgets/manager_picker_dropdown.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Head-to-Head: zwei Manager wählen → Bilanz aus `v_head_to_head`.
class HeadToHeadPage extends ConsumerWidget {
  const HeadToHeadPage({required this.leagueId, super.key});

  static const String routeName = 'league-head-to-head';

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final managersAsync = ref.watch(h2hManagersProvider(leagueId));
    final managerAId = ref.watch(selectedH2hManagerAProvider(leagueId));
    final managerBId = ref.watch(selectedH2hManagerBProvider(leagueId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Head-to-Head'),
        leading: IconButton(
          tooltip: 'Zum Dashboard',
          onPressed: () => context.go(AppRoutes.leagueDashboard(leagueId)),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref, managerAId, managerBId),
          child: managersAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => HeadToHeadErrorView(
              error: error,
              onRetry: () => ref.invalidate(h2hManagersProvider(leagueId)),
            ),
            data: (managers) => _HeadToHeadBody(
              leagueId: leagueId,
              managers: managers,
              managerAId: managerAId,
              managerBId: managerBId,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(
    WidgetRef ref,
    String? managerAId,
    String? managerBId,
  ) async {
    ref.invalidate(h2hManagersProvider(leagueId));
    if (managerAId != null &&
        managerBId != null &&
        managerAId != managerBId) {
      ref.invalidate(
        headToHeadRecordProvider((
          leagueId: leagueId,
          managerId: managerAId,
          opponentId: managerBId,
        )),
      );
    }
    try {
      await ref.read(h2hManagersProvider(leagueId).future);
    } on Object {
      // Fehler steckt im AsyncValue.
    }
  }
}

class _HeadToHeadBody extends ConsumerWidget {
  const _HeadToHeadBody({
    required this.leagueId,
    required this.managers,
    required this.managerAId,
    required this.managerBId,
  });

  final String leagueId;
  final List<HeadToHeadManager> managers;
  final String? managerAId;
  final String? managerBId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (managers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: const [
          HeadToHeadEmptyState(
            icon: Icons.groups_outlined,
            title: 'Keine Manager',
            body:
                'Sobald Season-Einträge für diese Liga existieren, kannst du '
                'hier Head-to-Head-Bilanzen vergleichen.',
          ),
        ],
      );
    }

    final pickerA = ManagerPickerDropdown(
      label: 'Manager A',
      managers: managers,
      value: managerAId,
      excludeId: managerBId,
      onChanged: (value) {
        ref.read(selectedH2hManagerAProvider(leagueId).notifier).state = value;
      },
    );
    final pickerB = ManagerPickerDropdown(
      label: 'Manager B',
      managers: managers,
      value: managerBId,
      excludeId: managerAId,
      onChanged: (value) {
        ref.read(selectedH2hManagerBProvider(leagueId).notifier).state = value;
      },
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = AppBreakpoints.isMediumOrUp(constraints.maxWidth);
        final padding = EdgeInsets.fromLTRB(
          wide ? 24 : 16,
          16,
          wide ? 24 : 16,
          32,
        );

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: pickerA),
                  const SizedBox(width: 16),
                  Expanded(child: pickerB),
                ],
              )
            else ...[
              pickerA,
              const SizedBox(height: 12),
              pickerB,
            ],
            const SizedBox(height: 24),
            _ComparisonSection(
              leagueId: leagueId,
              managerAId: managerAId,
              managerBId: managerBId,
            ),
          ],
        );
      },
    );
  }
}

class _ComparisonSection extends ConsumerWidget {
  const _ComparisonSection({
    required this.leagueId,
    required this.managerAId,
    required this.managerBId,
  });

  final String leagueId;
  final String? managerAId;
  final String? managerBId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aId = managerAId;
    final bId = managerBId;

    if (aId == null || bId == null) {
      return const HeadToHeadEmptyState(
        icon: Icons.compare_arrows_outlined,
        title: 'Zwei Manager wählen',
        body:
            'Wähle oben zwei unterschiedliche Manager, um ihre direkte '
            'Bilanz zu sehen.',
      );
    }

    if (aId == bId) {
      return const HeadToHeadEmptyState(
        icon: Icons.person_off_outlined,
        title: 'Unterschiedliche Manager nötig',
        body: 'Bitte zwei verschiedene Manager auswählen.',
      );
    }

    final query = (
      leagueId: leagueId,
      managerId: aId,
      opponentId: bId,
    );
    final recordAsync = ref.watch(headToHeadRecordProvider(query));

    return recordAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: AppLoadingView(),
      ),
      error: (error, _) => HeadToHeadErrorView(
        error: error,
        onRetry: () => ref.invalidate(headToHeadRecordProvider(query)),
      ),
      data: (record) {
        if (record == null || !record.hasGames) {
          return const HeadToHeadEmptyState(
            icon: Icons.sports_football_outlined,
            title: 'Noch keine Matchups',
            body:
                'Zwischen diesen beiden Managern sind noch keine '
                'gemeinsamen Spiele erfasst.',
          );
        }
        return HeadToHeadComparisonCard(record: record);
      },
    );
  }
}
