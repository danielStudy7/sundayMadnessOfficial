import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_info.dart';

/// Avatar + Name (+ optionaler Status) am Profilkopf.
///
/// Bei [isOwn] öffnet ein Tap auf den Avatar das Edit-Sheet.
class ManagerProfileHeader extends StatelessWidget {
  const ManagerProfileHeader({
    required this.info,
    this.isOwn = false,
    this.isBusy = false,
    this.onEditAvatar,
    super.key,
  });

  final ManagerInfo info;
  final bool isOwn;
  final bool isBusy;
  final VoidCallback? onEditAvatar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        _AvatarButton(
          info: info,
          isOwn: isOwn,
          isBusy: isBusy,
          onEditAvatar: onEditAvatar,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.displayName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (info.fullName != null &&
                  info.fullName!.trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  info.fullName!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (isOwn) ...[
                const SizedBox(height: 4),
                Text(
                  isBusy ? 'Avatar wird aktualisiert…' : 'Tippe auf den Avatar zum Ändern',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (info.isAusgetreten) ...[
                const SizedBox(height: 8),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: const Text('Ausgetreten'),
                  avatar: Icon(
                    Icons.person_off_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({
    required this.info,
    required this.isOwn,
    required this.isBusy,
    required this.onEditAvatar,
  });

  final ManagerInfo info;
  final bool isOwn;
  final bool isBusy;
  final VoidCallback? onEditAvatar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final avatar = CircleAvatar(
      radius: 36,
      backgroundColor: scheme.surfaceContainerHighest,
      foregroundImage:
          info.avatarUrl == null ? null : NetworkImage(info.avatarUrl!),
      child: Text(
        info.initial,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    Widget content = avatar;
    if (isBusy) {
      content = Stack(
        alignment: Alignment.center,
        children: [
          avatar,
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.scrim.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: scheme.onPrimary,
              ),
            ),
          ),
        ],
      );
    }

    if (!isOwn || onEditAvatar == null) {
      return content;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isBusy ? null : onEditAvatar,
        customBorder: const CircleBorder(),
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            content,
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: scheme.secondary,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 2),
              ),
              child: Icon(
                Icons.edit,
                size: 14,
                color: scheme.onSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
