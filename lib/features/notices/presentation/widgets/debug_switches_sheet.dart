import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/localization/app_locales.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/notices_controller.dart';

/// Opened by the bug icon or by long-pressing the "Notices" title, in every
/// build. Switches the language and lets you show the error, empty and
/// rollback states on purpose without touching code.
class DebugSwitchesSheet extends ConsumerWidget {
  const DebugSwitchesSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const DebugSwitchesSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final switches = ref.watch(debugSwitchesProvider);
    final notifier = ref.read(debugSwitchesProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: Text('actions.changeLanguage'.tr()),
              trailing: Text('language.switchTo'.tr()),
              onTap: () {
                Navigator.of(context).pop();
                context.setLocale(
                  AppLocales.isBangla(context.locale)
                      ? AppLocales.en
                      : AppLocales.bn,
                );
              },
            ),
            const Divider(),
            ListTile(
              title: Text(
                'debug.title'.tr(),
                style: context.textStyles.titleMedium,
              ),
              subtitle: Text('debug.subtitle'.tr()),
            ),
            SwitchListTile(
              title: Text('debug.failNextLoad'.tr()),
              value: switches.failNextLoad,
              onChanged: notifier.setFailNextLoad,
            ),
            SwitchListTile(
              title: Text('debug.failNextSave'.tr()),
              value: switches.failNextSave,
              onChanged: notifier.setFailNextSave,
            ),
            SwitchListTile(
              title: Text('debug.emptyResponse'.tr()),
              value: switches.emptyResponse,
              onChanged: notifier.setEmptyResponse,
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt_rounded),
              title: Text('debug.resetReadState'.tr()),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(noticesControllerProvider.notifier).resetReadState();
              },
            ),
          ],
        ),
      ),
    );
  }
}
