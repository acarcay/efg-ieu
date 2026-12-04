import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/announcements_controller.dart';
import '../../data/announcements_repository_impl.dart';
import '../../domain/announcement.dart';

/// Interactive Supabase-backed comments bottom sheet for a club [Announcement].
class AnnouncementCommentsSheet extends ConsumerStatefulWidget {
  const AnnouncementCommentsSheet({super.key, required this.announcement});

  final Announcement announcement;

  @override
  ConsumerState<AnnouncementCommentsSheet> createState() =>
      _AnnouncementCommentsSheetState();
}

class _AnnouncementCommentsSheetState
    extends ConsumerState<AnnouncementCommentsSheet> {
  final _commentController = TextEditingController();
  List<AnnouncementComment> _comments = const [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetched = await ref
          .read(announcementsRepositoryProvider)
          .fetchComments(widget.announcement.id);
      if (mounted) {
        setState(() {
          _comments = fetched;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = ApiException.from(e).message;
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _sending) return;

    HapticFeedback.lightImpact();
    final userName = ref.read(authControllerProvider).user?.fullName ?? 'Kulüp Üyesi';
    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final created = await ref.read(announcementsRepositoryProvider).addComment(
            announcementId: widget.announcement.id,
            authorName: userName,
            content: text,
          );
      ref
          .read(announcementsControllerProvider.notifier)
          .incrementCommentCount(widget.announcement.id);
      if (mounted) {
        setState(() {
          _comments = [..._comments, created];
          _commentController.clear();
          _sending = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = ApiException.from(e).message;
          _sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        bottomInset + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Yorumlar (${_comments.length})',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            widget.announcement.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                : _comments.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                        child: Text(
                          _error ?? 'Henüz yorum yok. İlk yorumu sen yaz!',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: _comments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final c = _comments[index];
                          final initial = c.authorName.isNotEmpty
                              ? c.authorName[0].toUpperCase()
                              : 'Ü';
                          return Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: AppRadius.input,
                              border: Border.all(color: theme.colorScheme.outlineVariant),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppColors.primaryLight,
                                  child: Text(
                                    initial,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              c.authorName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.titleSmall,
                                            ),
                                          ),
                                          Text(
                                            c.timeLabel,
                                            style: textTheme.labelSmall?.copyWith(
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(c.content, style: textTheme.bodyMedium),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
          if (_error != null && _comments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: AppColors.high),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('announcement_comment_input'),
                  controller: _commentController,
                  enabled: !_sending,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendComment(),
                  decoration: const InputDecoration(
                    hintText: 'Yorum yaz...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.filled(
                key: const Key('announcement_comment_send'),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: _sending ? null : _sendComment,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(LucideIcons.send, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
