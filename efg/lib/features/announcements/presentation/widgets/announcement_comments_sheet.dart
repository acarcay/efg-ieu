import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/application/auth_controller.dart';
import '../../domain/announcement.dart';

class _CommentItem {
  const _CommentItem({
    required this.author,
    required this.timeLabel,
    required this.text,
  });

  final String author;
  final String timeLabel;
  final String text;
}

/// Interactive comments bottom sheet for a club [Announcement].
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
  late final List<_CommentItem> _comments;

  @override
  void initState() {
    super.initState();
    _comments = [
      const _CommentItem(
        author: 'Ali Demir',
        timeLabel: '2 saat önce',
        text: 'Bilgilendirme için teşekkürler, kesinlikle orada olacağım!',
      ),
      if (widget.announcement.commentsCount > 1)
        const _CommentItem(
          author: 'Zeynep Kaya',
          timeLabel: '1 saat önce',
          text: 'Takvimime ekledim, sunum öncesi görüşmek üzere.',
        ),
    ];
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();
    final userName = ref.read(authControllerProvider).user?.fullName ?? 'Acar Acay';
    setState(() {
      _comments.add(
        _CommentItem(
          author: userName,
          timeLabel: 'Şimdi',
          text: text,
        ),
      );
      _commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _comments.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final c = _comments[index];
                final initial = c.author.isNotEmpty ? c.author[0].toUpperCase() : 'Ü';
                return Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: AppRadius.input,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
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
                                    c.author,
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
                            Text(c.text, style: textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('announcement_comment_input'),
                  controller: _commentController,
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
                onPressed: _sendComment,
                icon: const Icon(LucideIcons.send, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
