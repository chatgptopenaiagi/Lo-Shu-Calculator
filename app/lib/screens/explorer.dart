import 'package:material_ui/material_ui.dart';

import '../core/catalog.dart';
import '../core/session.dart';
import '../mathematics/annual.dart';
import '../reports/serialization.dart';
import '../services/files.dart';
import '../widgets/layout.dart';
import 'profile.dart';

class YearExplorer extends StatefulWidget {
  const YearExplorer({super.key, this.initial});
  final String? initial;
  @override
  State<YearExplorer> createState() => _YearExplorerState();
}

String _short(Year year) {
  final s = year.text;
  return s.length < 90
      ? s
      : '${s.substring(0, 30)}…${s.substring(s.length - 25)}';
}

class _YearExplorerState extends State<YearExplorer> {
  final top = GlobalKey();
  Year read(TextEditingController field) =>
      Year(field.text.replaceFirst(RegExp('^−'), '-'));
  late Year value = Year(widget.initial ?? '${CivilDate.today().year}');
  late final focus = TextEditingController(text: value.text);
  late final start = TextEditingController(text: value.shift(-9).text);
  late final end = TextEditingController(text: value.shift(9).text);
  late final other = TextEditingController(text: value.shift(100).text);
  final factor = TextEditingController(text: '1');
  late Year moved = value.shift(9), k = Year('1');
  late Year from = Year(start.text), to = Year(end.text);
  Year? second;
  bool compare = false;
  bool error = false, factorError = false, rangeError = false;
  int? selected;
  int page = 0;
  late Year pageStart = from;

  @override
  void dispose() {
    for (final c in [focus, start, end, other, factor]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Bound visible rows by page length, not by the magnitude of the interval.
  int get limit =>
      from.text.length > 10000 ||
          to.text.length > 10000 ||
          (second?.text.length ?? 0) > 10000
      ? 2
      : 18;
  int get step =>
      (from.compareTo(to) > 0 ? -1 : 1) * (selected == null ? 1 : 9);
  void go([int change = 0]) {
    try {
      final y = read(focus).shift(change);
      setState(() {
        value = y;
        focus.text = y.text;
        error = false;
        moved = value.repeat(k);
      });
    } on FormatException {
      setState(() => error = true);
    }
  }

  void testOffset() {
    try {
      final y = read(focus);
      final cycles = read(factor);
      setState(() {
        value = y;
        k = cycles;
        moved = y.repeat(k);
        factorError = error = false;
      });
    } on FormatException {
      try {
        read(focus);
        setState(() => factorError = true);
      } on FormatException {
        setState(() => error = true);
      }
    }
  }

  void setRange() {
    try {
      final a = read(start), b = read(end), c = compare ? read(other) : null;
      setState(() {
        from = a;
        to = b;
        second = c;
        pageStart = a;
        page = 0;
        rangeError = false;
      });
    } on FormatException {
      setState(() => rangeError = true);
    }
  }

  Future<void> save(List<(Year, Year?)> items, String format) async {
    final t = context.words;
    try {
      final done = await ReportFiles.save(
        exportYears(t, items, format),
        format,
        base: 'Lo-Shu-Years',
      );
      if (done && mounted) message(context, t('saved'));
    } catch (_) {
      if (mounted) message(context, t('errorExport'));
    }
  }

  Widget exports(String key, List<(Year, Year?)> rows) => ActionsRow([
    Text(context.words(key)),
    for (final f in ['json', 'csv'])
      OutlinedButton(
        key: Key('$key-$f'),
        onPressed: rows.isEmpty ? null : () => save(rows, f),
        child: Text(f.toUpperCase()),
      ),
  ]);

  Widget field(String label, TextEditingController input, VoidCallback run) =>
      TextField(
        key: Key(label),
        controller: input,
        enableIMEPersonalizedLearning: false,
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(labelText: context.words(label)),
        onSubmitted: (_) => run(),
      );

  Widget integerPanel() {
    final t = context.words;
    final n = value.number;
    return Panel(
      accent: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field('extended', focus, go),
          smallGap,
          if (error) Note(t('invalidYear'), error: true),
          ActionLink(
            t('calculate'),
            Icons.functions,
            go,
            primary: true,
            key: const Key('calculate-year'),
          ),
          if (!error) ...[
            gap,
            Semantics(
              liveRegion: true,
              child: Heading('N(${_short(value)}) = $n'),
            ),
            Text(
              t.name(n),
              style: context.type.titleMedium?.copyWith(
                color: context.colors.primary,
              ),
            ),
            smallGap,
            if (value.digits.length > 89) Caption(t('shortened')),
            Kicker(t('navigate')),
            smallGap,
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final distance in [1, 9, 100, 1000])
                  Wrap(
                    children: [
                      for (final sign in [-1, 1])
                        TextButton(
                          key: Key('move-${sign * distance}'),
                          onPressed: () => go(sign * distance),
                          child: Text('${sign < 0 ? '−' : '+'}$distance'),
                        ),
                    ],
                  ),
              ],
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(t('steps')),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('digitMethod')),
                smallGap,
                Text(t('signedMethod')),
                gap,
                for (final line in value.steps) Text(line),
                gap,
                Text('1 + ((1 − (${_short(value)})) mod 9) = $n'),
                gap,
              ],
            ),
            TextButton.icon(
              onPressed: () => openScreen(context, ProfilePage(n, year: value)),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(t('openProfile')),
            ),
            exports('exportYear', [(value, null)]),
          ],
        ],
      ),
    );
  }

  Widget offsetPanel() {
    final t = context.words;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Kicker(t('periodicity')),
          gap,
          const Heading(periodicity),
          smallGap,
          Text(t('periodNote')),
          gap,
          field('kLabel', factor, testOffset),
          smallGap,
          if (factorError) Note(t('invalidYear'), error: true),
          ActionLink(
            t('tryK'),
            Icons.all_inclusive,
            testOffset,
            key: const Key('tryK'),
          ),
          if (!error && !factorError) ...[
            gap,
            Text(
              '${_short(value)} + 9 × (${_short(k)}) = ${_short(moved)}',
              style: context.type.titleMedium,
            ),
            gap,
            Note(
              'N(${_short(value)}) = N(${_short(moved)}) = ${moved.number}',
              icon: Icons.check_circle_outline,
            ),
            if ([k, value, moved].any((y) => y.text.length >= 90)) ...[
              smallGap,
              Caption(t('shortened')),
              smallGap,
              exports('exportOffset', [(value, moved)]),
            ],
          ],
          gap,
          Caption(t('integerNote')),
        ],
      ),
    );
  }

  Widget yearsPanel() {
    final t = context.words;
    final found = pageStart
        .through(to, filter: selected)
        .take(limit + 1)
        .toList();
    final offset = Year(from.negative ? from.digits : '-${from.text}');
    final rows = [
      for (final y in found.take(limit))
        (y, second == null ? null : second! + (y + offset)),
    ];
    final dir = from.compareTo(to) > 0 ? -1 : 1;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Heading(t('range')),
          smallGap,
          Text(t('rangeHint')),
          gap,
          FlowPair(
            field('start', start, setRange),
            field('end', end, setRange),
            breakAt: 500,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: compare,
            title: Text(t('comparePeriods')),
            onChanged: (v) {
              setState(() => compare = v);
              setRange();
            },
          ),
          if (compare) ...[smallGap, field('second', other, setRange), gap],
          Kicker(t('filter')),
          smallGap,
          ActionsRow([
            for (final n in <int?>[null, 1, 2, 3, 4, 5, 6, 7, 8, 9])
              ChoiceChip(
                key: Key('filter-$n'),
                selected: selected == n,
                label: Text(n == null ? t('all') : '$n'),
                onSelected: (_) {
                  setState(() {
                    selected = n;
                    page = 0;
                    pageStart = from;
                  });
                  setRange();
                },
              ),
          ]),
          if (rangeError) ...[smallGap, Note(t('invalidYear'), error: true)],
          gap,
          ActionsRow([
            ActionLink(
              t('show'),
              Icons.view_list_outlined,
              setRange,
              primary: true,
              key: const Key('show-years'),
            ),
            if (!rangeError) Caption('${_short(from)} → ${_short(to)}'),
          ]),
          gap,
          if (rangeError)
            const SizedBox.shrink()
          else if (rows.isEmpty)
            Text(t('noYears'))
          else ...[
            if (rows.any(
              (r) => r.$1.text.length >= 90 || (r.$2?.text.length ?? 0) >= 90,
            ))
              Caption(t('shortened')),
            for (final (y, z) in rows)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.colors.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(child: yearRow(y)),
                    if (z != null) Expanded(child: yearRow(z)),
                  ],
                ),
              ),
            gap,
            ActionsRow([
              IconButton(
                key: const Key('prev-page'),
                tooltip: t('prev'),
                onPressed: page == 0
                    ? null
                    : () => setState(() {
                        page--;
                        pageStart = page == 0
                            ? from
                            : pageStart.shift(-step * limit);
                      }),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Text('${t('page')} ${page + 1}'),
              IconButton(
                key: const Key('next-page'),
                tooltip: t('next'),
                onPressed: found.length <= limit
                    ? null
                    : () => setState(() {
                        page++;
                        pageStart = found[limit];
                      }),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
              exports('exportPage', rows),
            ]),
          ],
          if (dir < 0) Caption('${t('year')} − ${step.abs()}'),
        ],
      ),
    );
  }

  Widget yearRow(Year y) => InkWell(
    onTap: () {
      focus.text = y.text;
      go();
      Scrollable.ensureVisible(top.currentContext!);
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
      child: Wrap(
        spacing: 12,
        children: [
          Text(_short(y), style: context.type.titleMedium),
          Text(
            '${y.number} · ${context.words.name(y.number)}',
            style: context.type.titleMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Frame(
    title: 'years',
    body: Column(
      key: top,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Note(context.words('yearNote')),
        gap,
        FlowPair(integerPanel(), offsetPanel()),
        gap,
        yearsPanel(),
      ],
    ),
  );
}
