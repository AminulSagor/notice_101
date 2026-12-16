import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/relative_time.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice.dart';
import 'notice_category_icon.dart';

/// One notice. Tapping opens it in place; there is no detail screen.
///
/// The card expands to show the full text. Unread does not rely on colour
/// alone: unread cards carry the word "New" and full strength; read cards
/// fade back.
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
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                fontSize: 15,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: spacing.xxs),
                            Text(
                              meta,
                              style: text.bodySmall?.copyWith(
                                fontSize: 13,
                                height: 1.3,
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
    return Text(
      'notice.new'.tr(),
      style: context.textStyles.labelLarge?.copyWith(
        fontSize: 14,
        color: context.colors.primary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// The opened notice's full text, inside the expanded card.
class _NoticeBody extends StatelessWidget {
  const _NoticeBody({required this.notice, required this.onLinkTap});

  final Notice notice;
  final ValueChanged<String> onLinkTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final link = notice.link;
    return Padding(
      padding: EdgeInsets.only(top: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.body(context.locale.languageCode),
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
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
