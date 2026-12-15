import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lo_shu_calculator/core/catalog.dart';
import 'package:lo_shu_calculator/core/session.dart';
import 'package:lo_shu_calculator/main.dart';
import 'package:lo_shu_calculator/mathematics/annual.dart';
import 'package:lo_shu_calculator/mathematics/square.dart';
import 'package:lo_shu_calculator/screens/profile.dart';
import 'package:lo_shu_calculator/screens/square.dart';
import 'package:material_ui/material_ui.dart';

late Catalog data;
Finder item(String key) => find.byKey(Key(key)).first;

extension Workflow on WidgetTester {
  Future<void> size(double width, double height) async {
    view.devicePixelRatio = 1;
    view.physicalSize = Size(width, height);
    await pumpAndSettle();
  }

  Future<Session> launch({
    double width = 1240,
    double height = 820,
    String language = 'en',
    double scale = 1,
    bool dark = true,
  }) async {
    await size(width, height);
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);
    final s = Session(data, initial: language)
      ..scale = scale
      ..dark = dark;
    await pumpWidget(
      RepaintBoundary(
        key: const Key('app-frame'),
        child: LoShuApp(session: s),
      ),
    );
    await pumpAndSettle();
    return s;
  }

  Future<void> input(String key, String value) async {
    final field = item(key);
    await ensureVisible(field);
    await enterText(field, value);
    await pumpAndSettle();
  }

  Future<void> click(Finder target) async {
    await ensureVisible(target);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget);
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> tapKey(String key) => click(item(key));
  Future<void> fill(
    String y, {
    String d = '15',
    String m = '6',
    String name = '',
  }) async {
    if (name.isNotEmpty) await input('name', name);
    await input('day', d);
    await input('month', m);
    await input('year', y);
  }

  Future<void> back() async {
    await binding.handlePopRoute();
    await pumpAndSettle();
  }

  Future<void> capture(String name) async {
    final out = Platform.environment['LO_SHU_SCREEN_TESTS'];
    if (out == null) return;
    final context = element(find.byType(Scaffold).first);
    await runAsync(() async {
      await Future.wait(
        widgetList<Image>(
          find.byType(Image),
        ).map((image) => precacheImage(image.image, context)),
      );
      if (name == 'gallery') {
        await Future.wait([
          for (var n = 1; n <= 9; n++)
            precacheImage(AssetImage(illustration(n)), context),
        ]);
      }
    });
    await pumpAndSettle();
    final boundary = renderObject<RenderRepaintBoundary>(item('app-frame'));
    await runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('$out/$name.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    data = await Catalog.load();
    for (final e in {
      'Source Sans': ['SourceSans', 'SourceSansBold'],
      'Lora': ['Lora'],
      'Trigrams': ['Trigrams'],
    }.entries) {
      final loader = FontLoader(e.key);
      for (final font in e.value) {
        loader.addFont(rootBundle.load('assets/fonts/$font.ttf'));
      }
      await loader.load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  testWidgets('Accessible home, illustrated modes, labels and contrast', (
    t,
  ) async {
    final s = await t.launch(width: 412, height: 915);
    expect(
      t.getSemantics(item('calculate')).label,
      contains(s.words('calculate')),
    );
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    s.update(() => s.dark = false);
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(textContrastGuideline));
    await t.size(1240, 880);
    await t.tapKey('lang-de');
    await t.capture('light-de');
    await t.tapKey('square');
    await t.tapKey('cell-8');
    expect(t.getSemantics(item('cell-8')).label, contains(s.words.name(8)));
    await t.tapKey('line-7');
    await t.capture('square-de');
    await t.tapKey('symbols');
    await t.capture('symbols-de');
    await t.tapKey('element-earth');
    await t.capture('elements-de');
    expect(find.text('3/9 ≈ 33,33%'), findsOneWidget);
  });

  for (final code in ['en', 'ro', 'de']) {
    testWidgets('Home contrast in $code on phone and desktop', (t) async {
      final session = await t.launch(width: 412, height: 915, language: code);
      for (final dark in [true, false]) {
        session.update(() => session.dark = dark);
        for (final frame in [const Size(412, 915), const Size(1240, 820)]) {
          await t.size(frame.width, frame.height);
          await expectLater(
            t,
            meetsGuideline(textContrastGuideline),
            reason: '$code dark=$dark viewport=$frame',
          );
        }
      }
    });
  }

  testWidgets('Motion controls and comparison of two periods', (t) async {
    final s = await t.launch(width: 1240, height: 910, language: 'ro');
    await t.tapKey('square');
    await t.click(find.byTooltip(s.words('play')));
    expect(find.byTooltip(s.words('pause')), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1700));
    await t.click(find.byTooltip(s.words('pause')));
    await t.back();
    s.update(() => s.reduceMotion = true);
    await t.pumpAndSettle();
    await t.tapKey('square');
    expect(find.byTooltip(s.words('play')), findsNothing);
    await t.back();
    await t.tapKey('years');
    await t.input('extended', '-1000');
    await t.input('kLabel', '1000');
    await t.tapKey('tryK');
    expect(find.text('N(-1000) = N(8000) = 3'), findsOneWidget);
    await t.capture('years-ro');
    await t.input('start', '1799');
    await t.input('end', '1803');
    await t.click(find.text(s.words('comparePeriods')));
    await t.input('second', '1899');
    await t.tapKey('show-years');
    expect(find.text('1800'), findsOneWidget);
    expect(find.text('1900'), findsOneWidget);
    await t.input('start', '');
    await t.tapKey('show-years');
    expect(find.text(s.words('invalidYear')), findsWidgets);
    expect(find.text('1900'), findsNothing);
  });

  testWidgets('Tab and Next follow the visible field order', (t) async {
    final s = await t.launch();
    await t.input('name', 'Mira');
    for (final (key, value) in [
      ('day', '03'),
      ('month', '02'),
      ('year', '2001'),
    ]) {
      if (key == 'month') {
        await t.testTextInput.receiveAction(TextInputAction.next);
      } else {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await t.pumpAndSettle();
      t.testTextInput.enterText(value);
      await t.pumpAndSettle();
      expect(t.widget<TextField>(item(key)).controller!.text, value);
    }
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(s.current!.number, 9);
    expect(s.current!.date.adjusted, 2000);
  });

  testWidgets(
    'Desktop text entry, birth profile, calculation, report and language switches',
    (t) async {
      final s = await t.launch();
      expect(find.text(s.words('discover')), findsOneWidget);
      await t.capture('home');
      await t.tapKey('calculate');
      expect(find.text(s.words('invalidDate')), findsOneWidget);
      await t.fill('1900', m: '2', d: '29');
      await t.tapKey('calculate');
      expect(s.current, isNull);
      await t.fill('1990', name: 'Mira');
      await t.tapKey('calculate');
      expect(s.current!.number, 1);
      expect(find.text('Mira'), findsWidgets);
      await t.capture('water');
      await t.tapKey('steps');
      expect(find.text('1 + 9 + 9 + 0 = 19'), findsOneWidget);
      for (final code in ['ro', 'de', 'en']) {
        await t.tapKey('lang-$code');
        expect(s.words.code, code);
        expect(find.text(s.words.name(1)), findsWidgets);
        expect(find.text(s.words.date(CivilDate(1990, 6, 15))), findsWidgets);
        expect(s.current!.name, 'Mira');
        expect(find.text(s.words('disclaimer')), findsWidgets);
      }
      await t.tapKey('save');
      for (final f in ['pdf', 'docx', 'json', 'csv', 'html', 'txt']) {
        expect(item('export-$f'), findsOneWidget);
      }
      await t.click(find.text(s.words('cancel')));
      await t.tapKey('settings');
      await t.tapKey('clear');
      await t.tapKey('confirm-clear');
      expect(s.current, isNull);
      expect(t.widget<TextField>(item('name')).controller!.text, isEmpty);
      expect(t.widget<TextField>(item('year')).controller!.text, isEmpty);
    },
  );

  testWidgets(
    'Keyboard, February picker, invalid centuries and the adjusted year zero',
    (t) async {
      final s = await t.launch(width: 390, height: 844, language: 'ro');
      await t.capture('mobile');
      await t.fill('2000', m: '2', d: '4');
      await t.tapKey('calendar');
      expect(item('pick-29'), findsOneWidget);
      await t.input('calendar-year', '100');
      expect(find.byKey(const Key('pick-29')), findsNothing);
      await t.input('calendar-year', '1');
      await t.tapKey('pick-3');
      await t.tapKey('calculate');
      expect(s.current!.date.adjusted, 0);
      expect(s.current!.number, 2);
      expect(find.text(s.words('zero')), findsWidgets);
      await t.back();
      await t.tapKey('calendar');
      await t.tapKey('pick-4');
      await t.tapKey('calculate');
      expect(s.current!.number, 1);
      await t.back();
      await t.fill('9999', d: '31', m: '12');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(s.current!.number, 2);
      expect(find.text(s.words('future')), findsWidgets);
      await t.tapKey('language');
      await t.click(find.text('Deutsch').last);
      expect(find.text(s.words('future')), findsWidgets);
      expect(s.words.code, 'de');
    },
  );

  testWidgets(
    'More than four digits, signed offsets, descending search and pagination',
    (t) async {
      final s = await t.launch();
      await t.tapKey('years');
      await t.input('extended', '−2');
      await t.tapKey('calculate-year');
      expect(find.text('N(-2) = 4'), findsOneWidget);
      await t.input('kLabel', '-100000000000000000000');
      await t.tapKey('tryK');
      expect(
        find.text('N(-2) = N(-900000000000000000002) = 4'),
        findsOneWidget,
      );
      await t.tapKey('move-9');
      expect(find.text('N(7) = 4'), findsOneWidget);
      await t.input('extended', '12x');
      await t.tapKey('calculate-year');
      expect(find.text(s.words('invalidYear')), findsOneWidget);
      expect(find.text('N(7) = 4'), findsNothing);
      final huge = '9' * 5000;
      await t.input('extended', huge);
      await t.tapKey('calculate-year');
      await t.tapKey('move-1');
      expect(
        t.widget<TextField>(item('extended')).controller!.text,
        '1${'0' * 5000}',
      );
      await t.input('start', '1000');
      await t.input('end', '-$huge');
      await t.tapKey('show-years');
      await t.tapKey('filter-1');
      expect(find.text('1000'), findsNWidgets(2));
      expect(find.text('991'), findsOneWidget);
      await t.tapKey('next-page');
      expect(find.text('838'), findsOneWidget);
      await t.tapKey('prev-page');
      await t.click(find.text('991'));
      expect(find.text('N(991) = 1'), findsOneWidget);
    },
  );

  testWidgets(
    'Magic square navigation, rotations, symbols, elements and all portraits',
    (t) async {
      final s = await t.launch();
      await t.tapKey('square');
      await t.tapKey('cell-8');
      expect(find.text('8 + 2 = 10'), findsWidgets);
      await t.tapKey('line-0');
      expect(find.text('4 + 9 + 2 = 15'), findsWidgets);
      await t.tapKey('symbols');
      await t.click(find.text(s.words('variants')).first);
      await t.tapKey('rotate');
      await t.tapKey('mirror');
      expect(find.text(s.words('transformed').toUpperCase()), findsWidgets);
      await t.tapKey('restore');
      await t.tapKey('element-earth');
      expect(find.byType(ElementsPage), findsOneWidget);
      await t.tapKey('earthLine');
      expect(find.text('8 + 5 + 2 = 15'), findsWidgets);
      await t.back();
      await t.back();
      await t.back();
      await t.tapKey('numbers');
      await t.size(1240, 1110);
      await t.capture('gallery');
      for (var n = 1; n <= 9; n++) {
        await t.tapKey('profile-$n');
        expect(t.widget<ProfilePage>(find.byType(ProfilePage)).number, n);
        expect(find.text(s.words('disclaimer')), findsWidgets);
        await t.back();
      }
    },
  );

  testWidgets('Three people share Earth and two share the same cell', (
    t,
  ) async {
    final s = await t.launch();
    await t.tapKey('compare');
    for (final (y, name) in [('2001', 'A'), ('1992', 'B'), ('2007', 'C')]) {
      await t.fill(y, name: name);
      await t.tapKey('add');
    }
    expect(s.people.map((p) => p.number), [8, 8, 2]);
    for (final eq in [
      '8 + 8 + 2 = 18',
      '1 + 8 = 9',
      '18 / 3 = 6',
      '8 + 2 = 10',
      '8 + 5 + 2 = 15',
    ]) {
      expect(find.text(eq), findsWidgets);
    }
    await t.tapKey('cell-8');
    await t.tapKey('show-pair');
    await t.tapKey('clear');
    await t.tapKey('confirm-clear');
    expect(s.people, isEmpty);
    expect(item('calculate'), findsOneWidget);
  });
  for (final lang in languages.keys) {
    testWidgets('High text scale, light mode, narrow and landscape in $lang', (
      t,
    ) async {
      final s = await t.launch(
        width: 320,
        height: 640,
        language: lang,
        scale: 1.6,
        dark: false,
      );
      s.update(() {
        s.reduceMotion = true;
        s.people.addAll([
          Person(CivilDate(2001, 3, 5), 'W' * 80),
          Person(CivilDate(2007, 3, 5)),
        ]);
      });
      await t.pumpAndSettle();
      await t.fill('1', name: 'A' * 80);
      await t.tapKey('calendar');
      await t.tapKey('pick-4');
      await t.tapKey('calculate');
      await t.tapKey('steps');
      await t.size(700, 320);
      await t.back();
      for (final section in [
        'settings',
        'square',
        'years',
        'numbers',
        'compare',
      ]) {
        await t.size(320, 640);
        await t.tapKey(section);
        if (section == 'square') {
          await t.tapKey('element-wood');
          await t.back();
        }
        await t.size(780, 380);
        await t.back();
      }
    });
  }
}
