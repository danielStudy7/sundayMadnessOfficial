import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunday_madness_official/core/router.dart';
import 'package:sunday_madness_official/features/achievements/domain/entities/manager_badge.dart';
import 'package:sunday_madness_official/features/achievements/presentation/providers/achievements_providers.dart';
import 'package:sunday_madness_official/features/achievements/presentation/utils/achievement_messages.dart';
import 'package:sunday_madness_official/features/achievements/presentation/widgets/award_badge_dialog.dart';
import 'package:sunday_madness_official/features/achievements/presentation/widgets/badge_grid_section.dart';
import 'package:sunday_madness_official/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:sunday_madness_official/features/import/data/io/read_path_bytes_io.dart'
    if (dart.library.html) 'package:sunday_madness_official/features/import/data/io/read_path_bytes_stub.dart'
    as path_bytes;
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_profile.dart';
import 'package:sunday_madness_official/features/manager/domain/failures/manager_failure.dart';
import 'package:sunday_madness_official/features/manager/presentation/providers/manager_providers.dart';
import 'package:sunday_madness_official/features/manager/presentation/utils/manager_messages.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/all_time_stats_section.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/career_rank_chart.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/manager_error_view.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/manager_profile_header.dart';
import 'package:sunday_madness_official/features/manager/presentation/widgets/trophy_room_section.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Manager-Profil: Avatar, Trophy Room, Rangverlauf, All-Time-Stats.
class ManagerProfilePage extends ConsumerStatefulWidget {
  const ManagerProfilePage({required this.managerId, super.key});

  static const String routeName = 'manager-profile';

  final String managerId;

  @override
  ConsumerState<ManagerProfilePage> createState() => _ManagerProfilePageState();
}

class _ManagerProfilePageState extends ConsumerState<ManagerProfilePage> {
  var _isAvatarBusy = false;

  Future<List<int>?> _readPickedBytes(PlatformFile file) async {
    if (file.bytes != null && file.bytes!.isNotEmpty) {
      return file.bytes;
    }
    if (file.readStream != null) {
      final chunks = <int>[];
      await for (final chunk in file.readStream!) {
        chunks.addAll(chunk);
      }
      if (chunks.isNotEmpty) {
        return chunks;
      }
    }
    final path = file.path;
    if (path != null && path.isNotEmpty) {
      return path_bytes.readPathBytes(path);
    }
    return null;
  }

  String _contentTypeForFile(PlatformFile file) {
    final ext = (file.extension ?? '').toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'application/octet-stream',
    };
  }

  Future<void> _showAvatarActions({required bool hasAvatar}) async {
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Foto wählen'),
                onTap: () => Navigator.pop(context, _AvatarAction.pick),
              ),
              if (hasAvatar)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Avatar entfernen',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  onTap: () => Navigator.pop(context, _AvatarAction.clear),
                ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Abbrechen'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );

    if (action == null || !mounted) {
      return;
    }

    switch (action) {
      case _AvatarAction.pick:
        await _pickAndUploadAvatar();
      case _AvatarAction.clear:
        await _clearAvatar();
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    if (_isAvatarBusy) {
      return;
    }

    final pick = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );
    if (pick == null || pick.files.isEmpty || !mounted) {
      return;
    }

    final file = pick.files.first;
    final bytes = await _readPickedBytes(file);
    if (bytes == null || bytes.isEmpty) {
      _showMessage(
        ManagerMessages.forFailure(const ManagerInvalidAvatarFailure()),
      );
      return;
    }

    setState(() => _isAvatarBusy = true);
    try {
      await ref.read(managerRepositoryProvider).uploadAvatar(
            bytes: bytes,
            contentType: _contentTypeForFile(file),
          );
      ref.invalidate(managerProfileProvider(widget.managerId));
      try {
        await ref.read(managerProfileProvider(widget.managerId).future);
      } on Object {
        // Fehler steckt im AsyncValue.
      }
      _showMessage(ManagerMessages.avatarUpdated);
    } on ManagerFailure catch (failure) {
      _showMessage(ManagerMessages.forFailure(failure));
    } catch (_) {
      _showMessage(ManagerMessages.forFailure(const ManagerUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isAvatarBusy = false);
      }
    }
  }

  Future<void> _clearAvatar() async {
    if (_isAvatarBusy) {
      return;
    }

    setState(() => _isAvatarBusy = true);
    try {
      await ref.read(managerRepositoryProvider).clearAvatar();
      ref.invalidate(managerProfileProvider(widget.managerId));
      try {
        await ref.read(managerProfileProvider(widget.managerId).future);
      } on Object {
        // Fehler steckt im AsyncValue.
      }
      _showMessage(ManagerMessages.avatarCleared);
    } on ManagerFailure catch (failure) {
      _showMessage(ManagerMessages.forFailure(failure));
    } catch (_) {
      _showMessage(ManagerMessages.forFailure(const ManagerUnknownFailure()));
    } finally {
      if (mounted) {
        setState(() => _isAvatarBusy = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _awardBadge() async {
    final awarded = await AwardBadgeDialog.show(
      context,
      managerId: widget.managerId,
    );
    if (awarded == true && mounted) {
      ref.invalidate(managerBadgesProvider(widget.managerId));
      _showMessage(AchievementMessages.badgeAwarded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final managerId = widget.managerId;
    final profileAsync = ref.watch(managerProfileProvider(managerId));
    final badgesAsync = ref.watch(managerBadgesProvider(managerId));
    final myManagerId = ref.watch(currentManagerIdProvider).valueOrNull;
    final isOwn = myManagerId != null && myManagerId == managerId;
    final canAward = ref.watch(canAwardBadgesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manager-Profil'),
        leading: IconButton(
          tooltip: 'Zurück',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.leagues);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(managerProfileProvider(managerId));
            ref.invalidate(managerBadgesProvider(managerId));
            try {
              await (
                ref.read(managerProfileProvider(managerId).future),
                ref.read(managerBadgesProvider(managerId).future),
              ).wait;
            } on Object {
              // Fehler steckt im AsyncValue.
            }
          },
          child: profileAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, _) => ManagerErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(managerProfileProvider(managerId)),
            ),
            data: (profile) => _ManagerProfileBody(
              profile: profile,
              badges: badgesAsync.valueOrNull ?? const <ManagerBadge>[],
              badgesLoading: badgesAsync.isLoading,
              isOwn: isOwn,
              isAvatarBusy: _isAvatarBusy,
              onEditAvatar: isOwn
                  ? () => _showAvatarActions(
                        hasAvatar: profile.info.avatarUrl != null,
                      )
                  : null,
              onAwardBadge: canAward ? _awardBadge : null,
            ),
          ),
        ),
      ),
    );
  }
}

enum _AvatarAction { pick, clear }

class _ManagerProfileBody extends StatelessWidget {
  const _ManagerProfileBody({
    required this.profile,
    required this.badges,
    required this.badgesLoading,
    required this.isOwn,
    required this.isAvatarBusy,
    required this.onEditAvatar,
    this.onAwardBadge,
  });

  final ManagerProfile profile;
  final List<ManagerBadge> badges;
  final bool badgesLoading;
  final bool isOwn;
  final bool isAvatarBusy;
  final VoidCallback? onEditAvatar;
  final VoidCallback? onAwardBadge;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        ManagerProfileHeader(
          info: profile.info,
          isOwn: isOwn,
          isBusy: isAvatarBusy,
          onEditAvatar: onEditAvatar,
        ),
        const SizedBox(height: 28),
        TrophyRoomSection(trophyRoom: profile.trophyRoom),
        const SizedBox(height: 28),
        if (badgesLoading && badges.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: AppLoadingView(),
          )
        else
          BadgeGridSection(
            badges: badges,
            onAward: onAwardBadge,
          ),
        const SizedBox(height: 28),
        CareerRankChart(points: profile.careerRanks),
        const SizedBox(height: 28),
        AllTimeStatsSection(stats: profile.allTimeStats),
      ],
    );
  }
}
