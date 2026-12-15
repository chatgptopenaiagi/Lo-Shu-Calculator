import 'package:material_ui/material_ui.dart';

import '../mathematics/square.dart';
import 'catalog.dart';

/// Deliberately ephemeral. No preferences, birth dates or names are serialized.
class Session extends ChangeNotifier {
  Session(this.catalog, {String initial = 'en'})
    : language = languages.containsKey(initial) ? initial : 'en';

  final Catalog catalog;
  String language;
  bool dark = true, reduceMotion = false;
  double scale = 1;
  Person? current;
  final List<Person> people = [];
  int generation = 0;
  Words get words => catalog.locales[language]!;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void changeLanguage(String value) => update(() => language = value);
  void clear() => update(() {
    current = null;
    people.clear();
    generation++;
  });
}

class Scope extends InheritedNotifier<Session> {
  const Scope({super.key, required Session state, required super.child})
    : super(notifier: state);
}

extension ViewState on BuildContext {
  Session get state => dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
  Words get words => state.words;
  Catalog get data => state.catalog;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get type => Theme.of(this).textTheme;
  bool get still => MediaQuery.disableAnimationsOf(this) || state.reduceMotion;
  double get textScale => MediaQuery.textScalerOf(this).scale(16) / 16;
}
