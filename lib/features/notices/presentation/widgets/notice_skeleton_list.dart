import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Gently pulsing placeholders shown while the first load runs.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key, this.count = 5});

  final int count;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: 'states.loading'.tr(),
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _pulse,
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.lg),
            itemCount: widget.count,
            separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
            itemBuilder: (_, _) => const _SkeletonRow(),
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = context.noticeColors.skeleton;
    Widget bar({double widthFactor = 1}) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: spacing.md,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(spacing.xs),
        ),
      ),
    );

    return Row(
      children: [
        Container(
          width: spacing.xxl + spacing.lg,
          height: spacing.xxl + spacing.lg,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(spacing.radiusMd),
          ),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(),
              SizedBox(height: spacing.sm),
              bar(widthFactor: 0.55),
            ],
          ),
        ),
      ],
    );
  }
}
