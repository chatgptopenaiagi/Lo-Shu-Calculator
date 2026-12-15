import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/session.dart';
import '../mathematics/square.dart';
import '../widgets/grid.dart';
import '../widgets/layout.dart';
import 'profile.dart';

class SquarePage extends StatefulWidget {
  const SquarePage({super.key, this.number, this.earth = false});
  final int? number;
  final bool earth;
  @override
  State<SquarePage> createState() => _SquarePageState();
}

class _SquarePageState extends State<SquarePage> {
  int? selected;
  int variant = 0;
  bool symbols = false;
  int? line;
  Timer? timer;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (selected == null) {
      selected = widget.number ?? context.state.current?.number ?? 5;
      if (widget.earth) line = 7;
    }
    if (context.still) {
      stop();
    }
  }

  void stop() {
    timer?.cancel();
    timer = null;
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  void change(VoidCallback action) {
    stop();
    setState(action);
  }

  void choose(int n) => change(() {
    selected = n;
    line = null;
  });
  void step() {
    setState(() {
      line = ((line ?? -1) + 1) % 13;
    });
  }

  void play() {
    if (timer != null) {
      change(() {});
      return;
    }
    step();
    timer = Timer.periodic(const Duration(milliseconds: 1600), (_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true || line == 12) {
        stop();
        if (mounted) setState(() {});
      } else {
        step();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final n = selected!;
    final mine = context.state.current?.number;
    final grid = context.data.square.transform(variant);
    final entries = [...grid.lines, ...grid.pairs];
    final trace = line == null ? [n, grid.opposite(n)] : entries[line!];
    final color = context.colors;
    return Frame(
      title: 'square',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('squareLead')),
          gap,
          FlowPair(
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Kicker(t(variant == 0 ? 'traditional' : 'transformed')),
                  smallGap,
                  LoGrid(
                    square: grid,
                    selected: n,
                    trace: trace,
                    opposite: line == null,
                    onTap: choose,
                    symbols: symbols,
                  ),
                  gap,
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      Square.equation(trace),
                      style: context.type.headlineMedium?.copyWith(
                        color: color.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  smallGap,
                  Center(
                    child: ActionsRow([
                      if (!context.still)
                        IconButton(
                          tooltip: t(timer == null ? 'play' : 'pause'),
                          icon: Icon(
                            timer == null
                                ? Icons.play_arrow_rounded
                                : Icons.pause,
                          ),
                          onPressed: play,
                        ),
                      IconButton(
                        tooltip: t('nextLine'),
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: () {
                          stop();
                          step();
                        },
                      ),
                      ActionLink(
                        t(symbols ? 'digits' : 'symbols'),
                        Icons.swap_horiz,
                        () => change(() => symbols = !symbols),
                        key: const Key('symbols'),
                      ),
                    ]),
                  ),
                  smallGap,
                  if (mine != null)
                    TextButton.icon(
                      icon: const Icon(Icons.star),
                      onPressed: () => choose(mine),
                      label: Text('${t('personal')} · $mine'),
                    ),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(t('variants')),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Caption('${t('variants')} · ${variant + 1}/8'),
                      smallGap,
                      ActionsRow([
                        ActionLink(
                          t('rotate'),
                          Icons.rotate_right,
                          () => change(() {
                            variant =
                                (variant >= 4 ? 4 : 0) + (variant + 1) % 4;
                            line = null;
                          }),
                          key: const Key('rotate'),
                        ),
                        ActionLink(
                          t('mirror'),
                          Icons.flip,
                          () => change(() {
                            variant =
                                (variant < 4 ? 4 : 0) + (4 - variant % 4) % 4;
                            line = null;
                          }),
                          key: const Key('mirror'),
                        ),
                        ActionLink(
                          t('restore'),
                          Icons.refresh,
                          () => change(() {
                            variant = 0;
                            line = null;
                            symbols = false;
                            selected = mine ?? 5;
                          }),
                          key: const Key('restore'),
                        ),
                      ]),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SymbolHeader(n),
                      gap,
                      Fact(
                        t('opposite'),
                        '${grid.opposite(n)} · ${t.name(grid.opposite(n))}',
                      ),
                      Fact(t('position'), t.cell(grid, n)),
                      ActionsRow([
                        ActionLink(
                          t('openProfile'),
                          Icons.menu_book_outlined,
                          () {
                            stop();
                            openScreen(context, ProfilePage(n));
                          },
                          primary: true,
                        ),
                        ActionLink(t('elements'), Icons.spa_outlined, () {
                          stop();
                          openScreen(
                            context,
                            ElementsPage(initial: context.data.element(n)),
                          );
                        }),
                      ]),
                    ],
                  ),
                ),
                gap,
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (start, end, key) in [
                        (0, 3, 'rows'),
                        (3, 6, 'columns'),
                        (6, 8, 'diagonals'),
                        (8, 13, 'pairs'),
                      ]) ...[
                        Kicker(t(key)),
                        smallGap,
                        ActionsRow([
                          for (var i = start; i < end; i++)
                            ChoiceChip(
                              key: Key('line-$i'),
                              label: Text(Square.equation(entries[i])),
                              selected: line == i,
                              onSelected: (_) => change(() {
                                line = i;
                                if (!entries[i].contains(selected)) {
                                  selected = entries[i].first;
                                }
                              }),
                            ),
                        ]),
                        gap,
                      ],
                      Fact(t('distinct'), '${grid.cells.toSet().length}'),
                      Fact(t('total'), '${grid.total}'),
                      Fact(
                        t('mean'),
                        '${grid.total} / ${grid.cells.length} = ${grid.mean}',
                      ),
                      Fact(t('middle'), '${grid.cells[4]}'),
                    ],
                  ),
                ),
              ],
            ),
            left: 9,
            right: 11,
          ),
          bigGap,
          Heading(t('elements')),
          gap,
          const ElementBars(),
        ],
      ),
    );
  }
}

class ElementBars extends StatelessWidget {
  const ElementBars({super.key, this.selected, this.onSelected});
  final String? selected;
  final ValueChanged<String>? onSelected;
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final data = context.data;
    final total = data.square.cells.length;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Kicker(t('distribution')),
          gap,
          for (final entry in data.associations.entries)
            ListTile(
              key: Key('element-${entry.key}'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 5,
              ),
              selected: entry.key == selected,
              leading: ElementIcon(entry.key, size: 32),
              trailing: const Icon(Icons.chevron_right),
              title: Wrap(
                spacing: 12,
                children: [
                  Text(t.label(entry.key)),
                  Text(entry.value.join(' · ')),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.ratio(entry.value.length, total)),
                  smallGap,
                  LinearProgressIndicator(
                    value: entry.value.length / total,
                    backgroundColor: context.colors.outlineVariant.withValues(
                      alpha: .5,
                    ),
                    minHeight: 5,
                  ),
                ],
              ),
              onTap: () => onSelected != null
                  ? onSelected!(entry.key)
                  : openScreen(context, ElementsPage(initial: entry.key)),
            ),
          gap,
          Caption(t('proportionNote')),
        ],
      ),
    );
  }
}

class ElementsPage extends StatefulWidget {
  const ElementsPage({super.key, this.initial = 'earth'});
  final String initial;
  @override
  State<ElementsPage> createState() => _ElementsPageState();
}

class _ElementsPageState extends State<ElementsPage> {
  late String active = widget.initial;
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final data = context.data;
    final numbers = data.associations[active]!;
    return Frame(
      title: 'elements',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ActionsRow([
            for (final key in data.associations.keys)
              ChoiceChip(
                label: Text(t.label(key)),
                avatar: ElementIcon(key, size: 21),
                selected: key == active,
                onSelected: (_) => setState(() => active = key),
              ),
          ]),
          gap,
          FlowPair(
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Art(numbers.first, aspect: 2.25),
                  gap,
                  Heading(t.label(active)),
                  smallGap,
                  Text(t.symbolism(active), style: context.type.bodyLarge),
                  gap,
                  Kicker(t('positions')),
                  for (final n in numbers)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('$n · ${t.name(n)}'),
                      subtitle: Text(
                        '${t.cell(data.square, n)} · ${t.profile(n)['direction']}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openScreen(context, ProfilePage(n)),
                    ),
                  if (active == 'earth')
                    ActionLink(
                      "${t('earthLine')} · ${Square.equation(numbers)}",
                      Icons.north_east,
                      () => openScreen(
                        context,
                        const SquarePage(number: 2, earth: true),
                      ),
                      key: const Key('earthLine'),
                    ),
                  gap,
                  Text(t('elementCycle')),
                ],
              ),
            ),
            ElementBars(
              selected: active,
              onSelected: (value) => setState(() => active = value),
            ),
          ),
        ],
      ),
    );
  }
}
