import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/providers/head_to_head_providers.dart';
import 'package:sunday_madness_official/features/head_to_head/presentation/widgets/head_to_head_comparison_card.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/cast_matchup_pick_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/finalize_matchup_input.dart';
import 'package:sunday_madness_official/features/matchups/domain/entities/spieltag_matchup.dart';
import 'package:sunday_madness_official/features/matchups/domain/failures/matchup_failure.dart';
import 'package:sunday_madness_official/features/matchups/presentation/providers/matchups_providers.dart';
import 'package:sunday_madness_official/features/matchups/presentation/utils/matchup_messages.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/finalize_matchup_dialog.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/matchup_error_view.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/matchup_rivalry_section.dart';
import 'package:sunday_madness_official/features/matchups/presentation/widgets/matchup_vote_panel.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Detail eines Matchups: Score, H2H, Rivalität, Prognosen, Finalize.
class MatchupDetailPage extends ConsumerStatefulWidget {
  const MatchupDetailPage({
    required this.leagueId,
    required this.matchupId,
    super.key,
  });

  static const String routeName = 'league-matchup-detail';

  final String leagueId;
  final String matchupId;

  @override
  ConsumerState<MatchupDetailPage> createState() => _MatchupDetailPageState();
}

class _MatchupDetailPageState extends ConsumerState<MatchupDetailPage> {
  var _savingPick = false;

  @override
  Widget build(BuildContext context) {
    final matchupAsync = ref.watch(matchupDetailProvider(widget.matchupId));
    final canManage = _canManage(ref, widget.leagueId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Matchup'),
        leading: IconButton(
          tooltip: 'Zu den Spieltagen',
          onPressed: () =>
              context.go(AppRoutes.leagueMatchups(widget.leagueId)),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          if (canManage)
            IconButton(
              tooltip: MatchupMessages.enterResult,
              onPressed: matchupAsync.valueOrNull == null
                  ? null
                  : () => _finalize(matchupAsync.valueOrNull!),
              icon: const Icon(Icons.scoreboard_outlined),
            ),
          const AccountMenuButton(),
        ],
      ),
      body: SafeArea(
        child: matchupAsync.when(
          loading: () => const AppLoadingView(),
          error: (error, _) => MatchupErrorView(
            error: error,
            onRetry: () =>
                ref.invalidate(matchupDetailProvider(widget.matchupId)),
          ),
          data: (matchup) => _MatchupDetailBody(
            leagueId: widget.leagueId,
            matchup: matchup,
            savingPick: _savingPick,
            onPick: (winnerId) => _castPick(matchup, winnerId),
            onRefresh: () async {
              ref.invalidate(matchupDetailProvider(widget.matchupId));
              try {
                await ref.read(matchupDetailProvider(widget.matchupId).future);
              } on Object {
                // Fehler im AsyncValue.
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> _castPick(SpieltagMatchup matchup, String winnerId) async {
    final managerId = await ref.read(currentManagerIdProvider.future);
    if (managerId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Kein Manager-Profil gefunden. Tritt zuerst einer Liga bei.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _savingPick = true);
    try {
      await ref.read(matchupsRepositoryProvider).castPick(
            CastMatchupPickInput(
              matchupId: matchup.id,
              managerId: managerId,
              predictedWinnerId: winnerId,
            ),
          );
      ref.invalidate(
        matchupPickSummaryProvider((
          matchupId: matchup.id,
          homeManagerId: matchup.homeManagerId,
          awayManagerId: matchup.awayManagerId,
        )),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(MatchupMessages.pickSaved)),
        );
      }
    } on MatchupFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(MatchupMessages.forFailure(failure))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _savingPick = false);
      }
    }
  }

  Future<void> _finalize(SpieltagMatchup matchup) async {
    final scores = await FinalizeMatchupDialog.show(
      context,
      matchup: matchup,
    );
    if (scores == null) {
      return;
    }

    try {
      await ref.read(matchupsRepositoryProvider).finalizeMatchup(
            FinalizeMatchupInput(
              matchupId: matchup.id,
              homePoints: scores.home,
              awayPoints: scores.away,
            ),
          );
      ref.invalidate(matchupDetailProvider(widget.matchupId));
      ref.invalidate(spieltagMatchupsProvider);
      ref.invalidate(matchupWeeksProvider(matchup.seasonId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(MatchupMessages.matchupFinalized)),
        );
      }
    } on MatchupFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(MatchupMessages.forFailure(failure))),
        );
      }
    }
  }

  static bool _canManage(WidgetRef ref, String leagueId) {
    final memberships = ref.watch(myLeaguesProvider).asData?.value;
    if (memberships != null) {
      for (final membership in memberships) {
        if (membership.league.id == leagueId) {
          return membership.role.canManageLeague;
        }
      }
    }

    final roleAsync = ref.watch(myLeagueRoleProvider(leagueId));
    if (roleAsync.hasError) {
      return true;
    }
    if (roleAsync.isLoading && memberships == null) {
      return true;
    }
    return roleAsync.asData?.value?.canManageLeague ?? true;
  }
}

class _MatchupDetailBody extends ConsumerWidget {
  const _MatchupDetailBody({
    required this.leagueId,
    required this.matchup,
    required this.savingPick,
    required this.onPick,
    required this.onRefresh,
  });

  final String leagueId;
  final SpieltagMatchup matchup;
  final bool savingPick;
  final ValueChanged<String> onPick;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rivalryAsync = ref.watch(
      matchupRivalryProvider((
        matchupId: matchup.id,
        leagueId: leagueId,
        homeManagerId: matchup.homeManagerId,
        awayManagerId: matchup.awayManagerId,
      )),
    );
    final pickAsync = ref.watch(
      matchupPickSummaryProvider((
        matchupId: matchup.id,
        homeManagerId: matchup.homeManagerId,
        awayManagerId: matchup.awayManagerId,
      )),
    );
    final h2hAsync = ref.watch(
      headToHeadRecordProvider((
        leagueId: leagueId,
        managerId: matchup.homeManagerId,
        opponentId: matchup.awayManagerId,
      )),
    );

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            MatchupMessages.weekLabel(matchup.week),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${matchup.homeName} vs ${matchup.awayName}',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(
                  matchup.isFinal
                      ? MatchupMessages.finalMatchup
                      : MatchupMessages.openMatchup,
                ),
              ),
              if (matchup.isPlayoff)
                const Chip(label: Text(MatchupMessages.playoff)),
              if (matchup.isConsolation)
                const Chip(label: Text(MatchupMessages.consolation)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            matchup.isFinal
                ? MatchupMessages.scoreLine(
                    matchup.homePoints,
                    matchup.awayPoints,
                  )
                : 'Noch kein Ergebnis',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          rivalryAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: AppLoadingIndicator()),
            ),
            error: (_, _) => MatchupRivalrySection(
              homeName: matchup.homeName,
              awayName: matchup.awayName,
              snapshot: null,
            ),
            data: (snapshot) => MatchupRivalrySection(
              homeName: matchup.homeName,
              awayName: matchup.awayName,
              snapshot: snapshot,
            ),
          ),
          const SizedBox(height: 12),
          h2hAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (HeadToHeadRecord? record) {
              if (record == null || !record.hasGames) {
                return const SizedBox.shrink();
              }
              return HeadToHeadComparisonCard(record: record);
            },
          ),
          const SizedBox(height: 12),
          pickAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: AppLoadingIndicator()),
            ),
            error: (error, _) => MatchupErrorView(error: error),
            data: (summary) => MatchupVotePanel(
              homeManagerId: matchup.homeManagerId,
              awayManagerId: matchup.awayManagerId,
              homeName: matchup.homeName,
              awayName: matchup.awayName,
              summary: summary,
              isOpen: matchup.isOpen,
              isSaving: savingPick,
              onPick: onPick,
            ),
          ),
        ],
      ),
    );
  }
}
