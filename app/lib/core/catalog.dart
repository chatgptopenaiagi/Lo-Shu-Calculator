import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:lo_shu_data/lo_shu_data.dart';

import '../mathematics/annual.dart';
import '../mathematics/square.dart';

const appName = 'Lo Shu Calculator';
const version = '1.0.0';
const languages = {'en': 'English', 'ro': 'Română', 'de': 'Deutsch'};
const formula = 'N(Y) = 1 + ((1 − Y) mod 9)';
const periodicity = 'N(Y + 9k) = N(Y)';

String illustration(int n) => 'assets/art/$n.jpg';
const logoPath = 'assets/icons/logo.png';

class Catalog {
  Catalog._(
    this.square,
    this.associations,
    this.trigrams,
    this.symbols,
    this.locales,
  );

  final Square square;
  final Map<String, List<int>> associations;
  final List<String?> trigrams;
  final List<String> symbols;
  final Map<String, Words> locales;

  String element(int n) =>
      associations.keys.firstWhere((k) => associations[k]!.contains(n));

  static Future<Catalog> load({AssetBundle? bundle}) async {
    Future<Map<String, dynamic>> read(String path) async => jsonDecode(
      await (bundle ?? rootBundle).loadString('$dataRoot/$path.json'),
    );
    final math = await read('mathematics');
    final square = Square(
      (math['square'] as List).expand((r) => (r as List).cast<int>()).toList(),
    );
    final associations = (math['elements'] as Map).map(
      (k, v) => MapEntry(k as String, (v as List).cast<int>()),
    );
    final locales = <String, Words>{};
    for (final code in languages.keys) {
      final translation = await read('translations/$code');
      final profiles = await read('profiles/$code');
      locales[code] = Words(code, translation, profiles);
    }
    return Catalog._(
      square,
      associations,
      (math['trigrams'] as List).cast<String?>(),
      (math['symbols'] as List).cast<String>(),
      locales,
    );
  }
}

class Words {
  Words(this.code, Map<String, dynamic> lang, Map<String, dynamic> content)
    : _strings = (lang['strings'] as Map).cast<String, String>(),
      _elements = lang['elements'],
      months = (lang['months'] as List).cast<String>(),
      weekdays = (lang['weekdays'] as List).cast<String>(),
      sections = (lang['sections'] as List).cast<String>(),
      _profiles = (content['profiles'] as List).cast<Map<String, dynamic>>();

  final String code;
  final Map<String, String> _strings;
  final Map<String, dynamic> _elements;
  final List<String> months, weekdays, sections;
  final List<Map<String, dynamic>> _profiles;

  String call(String key) => _strings[key]!;
  Map<String, dynamic> profile(int n) => _profiles[n - 1];
  String name(int n) => profile(n)['name'];
  String label(String key) => _elements[key]['label'];
  String symbolism(String key) => _elements[key]['symbolism'];
  String section(int n, String k) {
    final value = profile(n)[k];
    return value is List ? value.join(' · ') : value;
  }

  String date(CivilDate d) {
    final m = months[d.month - 1];
    final y = '${d.year}'.padLeft(4, '0');
    return switch (code) {
      'de' => '${d.day}. $m $y',
      _ => '${d.day} $m $y',
    };
  }

  String decimal(num n, {int places = 2}) {
    final value = n.toStringAsFixed(places);
    return code == 'en' ? value : value.replaceAll('.', ',');
  }

  String ratio(int count, int total) =>
      '$count/$total ≈ ${decimal(count * 100 / total)}%';
  String cell(Square square, int n) =>
      '${call('row')} ${square.row(n) + 1} · ${call('column')} ${square.column(n) + 1}';
  String lineName(int index) => switch (index) {
    < 3 => "${call('row')} ${index + 1}",
    < 6 => "${call('column')} ${index - 2}",
    _ => "${call('diagonal')} ${index - 5}",
  };
}
