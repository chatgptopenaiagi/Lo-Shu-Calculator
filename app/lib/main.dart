import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/catalog.dart';
import 'core/session.dart';
import 'screens/home.dart';
import 'services/self_test.dart';
import 'themes/studio.dart';

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in const {
      'Source Sans 3': 'SourceSans3-OFL.md',
      'Lora': 'lora-OFL.txt',
      'Noto Sans Symbols 2 (trigrams)': 'notosanssymbols2-OFL.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        font.key,
      ], await rootBundle.loadString('assets/fonts/${font.value}'));
    }
  });
  final catalog = await Catalog.load();
  final lang = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final app = LoShuApp(session: Session(catalog, initial: lang));
  if ((Platform.isWindows || Platform.isLinux) &&
      arguments.length == 1 &&
      arguments.single == '--self-test') {
    await verifyDesktop(catalog, app);
  } else {
    runApp(app);
  }
}

class LoShuApp extends StatelessWidget {
  const LoShuApp({super.key, required this.session});
  final Session session;
  @override
  Widget build(BuildContext context) => Scope(
    state: session,
    child: ListenableBuilder(
      listenable: session,
      builder: (context, _) => MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        locale: Locale(session.language),
        supportedLocales: languages.keys.map((code) => Locale(code)),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: studio(session.dark),
        themeAnimationDuration: session.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                media.textScaler.scale(16) / 16 * session.scale,
              ),
              disableAnimations:
                  media.disableAnimations || session.reduceMotion,
            ),
            child: child!,
          );
        },
        home: Home(key: ValueKey(session.generation)),
      ),
    ),
  );
}
