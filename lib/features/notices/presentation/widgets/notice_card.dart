import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/relative_time.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice.dart';
import 'notice_category_icon.dart';

/// One notice. Tapping opens it in place; there is no detail screen.
///
/// Unread does not rely on colour alone: unread cards have a bold title,
/// a dot with the word "New" and full strength; read cards fade back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.onLinkTap,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<String> onLinkTap;

  static const Duration _motion = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final noticeColors = context.noticeColors;
    final colors = context.colors;
    final text = context.textStyles;
    final locale = context.locale;
    final unread = !notice.isRead;
    final title = notice.title(locale.languageCode);
    final meta =
        '${formatRelativeTime(notice.publishedAt, DateTime.now(), locale)}'
        ' · ${notice.category.labelKey.tr()}';

    return AnimatedOpacity(
      duration: _motion,
      // Read notices fade back, but an open one stays easy to read.
      opacity: notice.isRead && !expanded ? noticeColors.readOpacity : 1,
      child: Material(
        color: unread ? noticeColors.unreadCard : noticeColors.readCard,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusMd),
          side: BorderSide(
            color: unread ? noticeColors.unreadBorder : noticeColors.readBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  label:
                      '${unread ? 'notice.unread'.tr() : 'notice.read'.tr()}. '
                      '$title. $meta',
                  hint: expanded
                      ? 'notice.collapseHint'.tr()
                      : 'notice.expandHint'.tr(),
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      NoticeCategoryIcon(category: notice.category),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: expanded ? null : 2,
                              overflow: expanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              style: text.titleSmall?.copyWith(
                                fontWeight: unread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: spacing.xxs),
                            Text(
                              meta,
                              style: text.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (unread) ...[
                        SizedBox(width: spacing.sm),
                        const _NewTag(),
                      ],
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: _motion,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: expanded
                      ? _NoticeBody(notice: notice, onLinkTap: onLinkTap)
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewTag extends StatelessWidget {
  const _NewTag();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: spacing.sm,
          height: spacing.sm,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: spacing.xs),
        Text(
          'notice.new'.tr(),
          style: context.textStyles.labelLarge?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _NoticeBody extends StatelessWidget {
  const _NoticeBody({required this.notice, required this.onLinkTap});

  final Notice notice;
  final ValueChanged<String> onLinkTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final link = notice.link;
    return Padding(
      // Lines the body up with the title, past the icon tile.
      padding: EdgeInsetsDirectional.only(
        top: spacing.md,
        start: spacing.iconTile + spacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.body(context.locale.languageCode),
            style: context.textStyles.bodyMedium,
          ),
          if (link != null && notice.hasLink) ...[
            SizedBox(height: spacing.md),
            ActionChip(
              avatar: Icon(
                Icons.attach_file_rounded,
                size: spacing.lg + spacing.xxs,
                color: context.colors.primary,
              ),
              label: Text(Uri.tryParse(link)?.host ?? link),
              tooltip: 'notice.attachment'.tr(),
              onPressed: () => onLinkTap(link),
            ),
          ],
        ],
      ),
    );
  }
}
