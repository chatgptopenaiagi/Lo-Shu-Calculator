import 'package:material_ui/material_ui.dart';

import '../core/catalog.dart';
import '../core/session.dart';
import '../services/files.dart';
import '../widgets/layout.dart';

Future<void> clearAll(BuildContext context) async {
  final t = context.words;
  final state = context.state;
  if (await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(t('clearQuestion')),
          content: Text(t('privacyNote')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t('cancel')),
            ),
            FilledButton(
              key: const Key('confirm-clear'),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(t('clear')),
            ),
          ],
        ),
      ) !=
      true) {
    return;
  }
  await ReportFiles.clearShares();
  state.clear();
  if (context.mounted) {
    message(context, t('cleared'));
    returnHome(context);
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final s = context.state;
    return Frame(
      title: 'settings',
      settings: true,
      width: 830,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Heading(t('appearance')),
                gap,
                Text(t('language')),
                smallGap,
                const LanguageSwitch(),
                gap,
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t('dark')),
                  value: s.dark,
                  onChanged: (v) => s.update(() => s.dark = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t('motion')),
                  value: s.reduceMotion,
                  onChanged: (v) => s.update(() => s.reduceMotion = v),
                ),
                gap,
                Text('${t('scale')} · ${(s.scale * 100).round()}%'),
                Slider(
                  min: .9,
                  max: 1.6,
                  divisions: 7,
                  value: s.scale,
                  label: '${(s.scale * 100).round()}%',
                  onChanged: (v) => s.update(() => s.scale = v),
                ),
              ],
            ),
          ),
          gap,
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Heading(t('privacy')),
                smallGap,
                Text(t('privacyNote')),
                gap,
                ActionLink(
                  t('clear'),
                  Icons.delete_outline,
                  () => clearAll(context),
                  key: const Key('clear'),
                ),
              ],
            ),
          ),
          gap,
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(t('about')),
                smallGap,
                const Heading(appName),
                smallGap,
                Caption('${t('version')} $version'),
                gap,
                Text(t('boundary')),
                gap,
                const Text(formula),
                const Text(periodicity),
                gap,
                Text(t('history')),
                gap,
                Text(t('attribution')),
                gap,
                Text(t('disclaimer')),
                gap,
                ActionLink(
                  t('licenses'),
                  Icons.article_outlined,
                  () => showLicensePage(
                    context: context,
                    applicationName: appName,
                    applicationVersion: version,
                    applicationIcon: Image.asset(logoPath, width: 60),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
