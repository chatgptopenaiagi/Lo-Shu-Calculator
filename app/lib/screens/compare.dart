import 'package:material_ui/material_ui.dart';

import '../core/session.dart';
import '../mathematics/annual.dart';
import '../mathematics/square.dart';
import '../widgets/date_form.dart';
import '../widgets/grid.dart';
import '../widgets/layout.dart';
import 'profile.dart';
import 'settings.dart';

class ComparePage extends StatefulWidget {
  const ComparePage({super.key});
  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  int first = 0, second = 1;
  int? selected;
  final anchor = GlobalKey();

  void add(Person p) {
    final s = context.state;
    s.update(() => s.people.add(p));
    if (s.people.length > 1) {
      second = s.people.length - 1;
      if (first == second) first = 0;
    }
    selected = p.number;
  }

  void remove(int i) {
    final s = context.state;
    s.update(() => s.people.removeAt(i));
    first = 0;
    second = 1;
    selected = null;
  }

  String label(int i) {
    final p = context.state.people[i];
    return '#${i + 1}  ${p.name.isEmpty ? context.words('person') : p.name}';
  }

  Widget entry(int i, Person p) {
    final t = context.words;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () =>
                  openScreen(context, ProfilePage(p.number, person: p)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label(i), style: context.type.titleMedium),
                  Text('${t.date(p.date)} · ${p.number} ${t.name(p.number)}'),
                  if (p.date.compareTo(CivilDate.today()) > 0)
                    Caption(t('future')),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: t('remove'),
            onPressed: () => remove(i),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }

  Widget oneCard(int i, bool isFirst) {
    final t = context.words;
    final s = context.state;
    final person = s.people[i];
    final n = person.number;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Kicker(t(isFirst ? 'firstPerson' : 'secondPerson')),
          smallGap,
          DropdownButton<int>(
            key: Key(isFirst ? 'firstPerson' : 'secondPerson'),
            value: i,
            isExpanded: true,
            items: [
              for (var a = 0; a < s.people.length; a++)
                DropdownMenuItem(
                  value: a,
                  child: Text(
                    label(a),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                if (isFirst) {
                  if (v == second) second = first;
                  first = v;
                } else {
                  if (v == first) first = second;
                  second = v;
                }
                selected = s.people[v].number;
              });
            },
          ),
          smallGap,
          Art(n, aspect: 2.6),
          gap,
          SymbolHeader(n),
          gap,
          Fact(t('birthDate'), t.date(person.date)),
          Fact(t('adjusted'), '${person.date.adjusted}'),
          Fact(t('element'), t.label(context.data.element(n))),
          Fact(t('direction'), t.profile(n)['direction']),
          for (final key in ['strengths', 'challenges']) ...[
            Kicker(t(key)),
            smallGap,
            Text(t.section(n, key)),
            gap,
          ],
          ActionLink(
            t('viewResult'),
            Icons.open_in_new,
            () => openScreen(context, ProfilePage(n, person: person)),
          ),
        ],
      ),
    );
  }

  Widget pairSection() {
    final t = context.words;
    final data = context.data;
    final people = context.state.people;
    final pair = Pair(people[first], people[second], data.square);
    final a = pair.a.number, b = pair.b.number;
    return Column(
      key: anchor,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t('groupSelect')),
        gap,
        FlowPair(oneCard(first, true), oneCard(second, false), breakAt: 665),
        gap,
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading('${label(first)}  ·  ${label(second)}'),
              gap,
              Fact(t('birthGap'), '${pair.birthGap}'),
              Fact(t('adjustedGap'), '${pair.adjustedGap}'),
              Fact(
                t('cycles'),
                '${pair.cycles}   ·   ${t('remainder')}  ${pair.remainder}',
              ),
              if (pair.a.number == pair.b.number) Fact(t('sameNumber'), '$a'),
              if (data.element(a) == data.element(b))
                Fact(t('sameElement'), t.label(data.element(a))),
              if (pair.opposite) Fact(t('opposite'), Square.equation([a, b])),
              if (pair.sharedLines.isNotEmpty) ...[
                Kicker(t('sharedLines')),
                smallGap,
                for (final i in pair.sharedLines)
                  Fact(t.lineName(i), Square.equation(data.square.lines[i])),
              ],
              Note(t('compareQuestion'), icon: Icons.forum_outlined),
            ],
          ),
        ),
      ],
    );
  }

  Widget groupSection() {
    final t = context.words;
    final data = context.data;
    final people = context.state.people;
    final markers = <int, List<int>>{};
    final values = people.map((p) => p.number).toList();
    for (final (i, n) in values.indexed) {
      (markers[n] ??= []).add(i + 1);
    }
    final number = selected ?? values.first;
    var total = Square.sum(values);
    final mean = total % people.length == 0
        ? '${total ~/ people.length}'
        : '≈ ${t.decimal(total / people.length)}';
    final steps = <String>[];
    while (total > 9) {
      final digits = '$total'.split('').map(int.parse).toList();
      steps.add(Square.equation(digits));
      total = Square.sum(digits);
    }
    return FlowPair(
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Heading(t('square')),
            gap,
            LoGrid(
              square: data.square,
              selected: number,
              markers: markers,
              onTap: (n) => setState(() => selected = n),
              opposite: true,
            ),
            gap,
            Fact(t('selected'), '$number · ${t.name(number)}'),
            Fact(t('opposite'), '${data.square.opposite(number)}'),
            if (markers.containsKey(number)) ...[
              Kicker(t('compared')),
              for (final index in markers[number]!) Text(label(index - 1)),
            ],
            gap,
            ActionLink(
              t('openProfile'),
              Icons.menu_book_outlined,
              () => openScreen(context, ProfilePage(number)),
            ),
          ],
        ),
      ),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Heading(t('group')),
            gap,
            Text(Square.equation(values), style: context.type.headlineSmall),
            for (final row in steps) Text(row, style: context.type.titleLarge),
            gap,
            Fact(
              t('mean'),
              '${Square.sum(values)} / ${people.length} ${mean.startsWith('≈') ? '' : '= '}$mean',
            ),
            Kicker(t('sharedNumbers')),
            smallGap,
            ActionsRow([
              for (final e in counts(values).entries)
                Chip(label: Text('${e.key} · ${t.name(e.key)} × ${e.value}')),
            ]),
            gap,
            Kicker(t('sharedElements')),
            smallGap,
            ActionsRow([
              for (final e in counts(values.map(data.element)).entries)
                Chip(
                  avatar: ElementIcon(e.key, size: 20),
                  label: Text('${t.label(e.key)} × ${e.value}'),
                ),
            ]),
            gap,
            Caption(t('observation')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final s = context.state;
    return Frame(
      title: 'compare',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('compareIntro')),
          gap,
          FlowPair(
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DateForm(onSubmit: add, add: true),
                  if (s.current != null && !s.people.contains(s.current)) ...[
                    smallGap,
                    ActionLink(
                      t('addCurrent'),
                      Icons.person_add_alt_1,
                      () => add(s.current!),
                      key: const Key('add-current'),
                    ),
                  ],
                ],
              ),
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Heading('${t('people')} · ${s.people.length}'),
                  gap,
                  for (final (i, p) in s.people.indexed) entry(i, p),
                  if (s.people.isEmpty) Caption(t('privacyNote')),
                  if (s.people.length >= 2)
                    ActionLink(
                      t('compare'),
                      Icons.compare_arrows,
                      () => Scrollable.ensureVisible(
                        anchor.currentContext!,
                        duration: context.still
                            ? Duration.zero
                            : const Duration(milliseconds: 330),
                      ),
                      primary: true,
                      key: const Key('show-pair'),
                    ),
                  smallGap,
                  ActionLink(
                    t('clear'),
                    Icons.delete_outline,
                    () => clearAll(context),
                    key: const Key('clear'),
                  ),
                ],
              ),
            ),
          ),
          if (s.people.isNotEmpty) ...[bigGap, groupSection()],
          if (s.people.length >= 2) ...[bigGap, pairSection()],
          gap,
          Caption(t('disclaimer')),
        ],
      ),
    );
  }
}
