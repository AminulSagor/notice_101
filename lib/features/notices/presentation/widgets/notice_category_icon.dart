import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice_category.dart';

class NoticeCategoryIcon extends StatelessWidget {
  const NoticeCategoryIcon({super.key, required this.category});

  final NoticeCategory category;

  IconData get _icon => switch (category) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Container(
      width: spacing.iconTile,
      height: spacing.iconTile,
      decoration: BoxDecoration(
        color: context.noticeColors.iconTile,
        borderRadius: BorderRadius.circular(spacing.radiusSm),
      ),
      child: Icon(
        _icon,
        size: spacing.xl - spacing.xxs,
        color: context.colors.primary,
      ),
    );
  }
}
