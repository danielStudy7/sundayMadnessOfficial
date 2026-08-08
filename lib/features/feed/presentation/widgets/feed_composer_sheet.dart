import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/feed/presentation/providers/feed_providers.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Composer für eigene Beiträge (`type = 'post'`).
class FeedComposerSheet extends ConsumerStatefulWidget {
  const FeedComposerSheet({required this.leagueId, super.key});

  final String leagueId;

  static Future<bool?> show(BuildContext context, {required String leagueId}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final height = MediaQuery.sizeOf(context).height * 0.55;
        return SizedBox(
          height: height,
          child: FeedComposerSheet(leagueId: leagueId),
        );
      },
    );
  }

  @override
  ConsumerState<FeedComposerSheet> createState() => _FeedComposerSheetState();
}

class _FeedComposerSheetState extends ConsumerState<FeedComposerSheet> {
  final _controller = TextEditingController();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = FeedMessages.composeEmpty);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref
          .read(feedControllerProvider(widget.leagueId).notifier)
          .createPost(text);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = FeedMessages.postError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Schließen',
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(context).maybePop(false),
                  icon: const Icon(Icons.close),
                ),
                Expanded(
                  child: Text(
                    FeedMessages.composeTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const AppLoadingIndicator.small()
                      : const Text(FeedMessages.composeSubmit),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                enabled: !_saving,
                decoration: InputDecoration(
                  hintText: FeedMessages.composeHint,
                  errorText: _error,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
