import 'package:material_ui/material_ui.dart';

import '../core/session.dart';
import '../mathematics/square.dart';
import 'layout.dart';

/// Selected, personal, opposite and traced cells each have a separate cue.
class LoGrid extends StatelessWidget {
  const LoGrid({
    super.key,
    required this.square,
    required this.selected,
    required this.onTap,
    this.trace = const [],
    this.symbols = false,
    this.markers = const {},
    this.opposite = false,
  });
  final Square square;
  final int selected;
  final ValueChanged<int> onTap;
  final List<int> trace;
  final Map<int, List<int>> markers;
  final bool symbols, opposite;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 426),
      child: AspectRatio(
        aspectRatio: 1,
        child: Column(
          children: [
            for (var row = 0; row < 3; row++)
              Expanded(
                child: Row(
                  children: [
                    for (var col = 0; col < 3; col++)
                      Expanded(
                        child: _tile(context, square.cells[row * 3 + col]),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _tile(BuildContext context, int n) {
    final t = context.words;
    final colors = context.colors;
    final active = selected == n;
    final mine = context.state.current?.number == n;
    final paired = opposite && square.opposite(selected) == n;
    final line = trace.contains(n);
    final positions = markers[n] ?? const [];
    final background = active
        ? colors.primary
        : line || paired
        ? colors.secondaryContainer
        : colors.surface;
    final fg = active
        ? colors.onPrimary
        : line || paired
        ? colors.onSecondaryContainer
        : colors.onSurface;
    final name = [
      '$n · ${t.name(n)}',
      t.cell(square, n),
      if (mine) t('personal'),
      if (paired) t('opposite'),
      if (positions.isNotEmpty) '${t('people')} ${positions.join(', ')}',
      if (line) Square.equation(trace),
    ].join('. ');
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Semantics(
        label: name,
        button: true,
        selected: active,
        excludeSemantics: true,
        onTap: () => onTap(n),
        child: Tooltip(
          message: name,
          child: AnimatedContainer(
            duration: context.still
                ? Duration.zero
                : const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                width: mine || line || paired ? 2.8 : 1,
                color: line || paired
                    ? colors.secondary
                    : mine
                    ? colors.primary
                    : colors.outlineVariant,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: Key('cell-$n'),
                borderRadius: BorderRadius.circular(15),
                onTap: () => onTap(n),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (symbols && n == 5)
                                Icon(Icons.adjust, size: 50, color: fg)
                              else if (symbols)
                                Text(
                                  context.data.trigrams[n - 1]!,
                                  style: TextStyle(
                                    fontSize: 50,
                                    color: fg,
                                    fontFamilyFallback: const ['Trigrams'],
                                  ),
                                )
                              else
                                Text(
                                  '$n',
                                  style: TextStyle(
                                    fontFamily: 'Lora',
                                    fontSize: 47,
                                    height: 1.04,
                                    color: fg,
                                  ),
                                ),
                              if (positions.isNotEmpty)
                                Text(
                                  positions.length <= 3
                                      ? positions.map((p) => '#$p').join(' ')
                                      : '× ${positions.length}',
                                  style: TextStyle(
                                    color: fg,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                )
                              else if (symbols)
                                Text(
                                  t.name(n),
                                  style: TextStyle(
                                    color: fg,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (mine)
                      Positioned(
                        top: 5,
                        right: 5,
                        child: Icon(Icons.star, size: 16, color: fg),
                      ),
                    if (paired)
                      Positioned(
                        bottom: 5,
                        left: 5,
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          size: 16,
                          color: fg,
                        ),
                      ),
                    if (line)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Icon(Icons.circle, size: 8, color: fg),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SymbolHeader extends StatelessWidget {
  const SymbolHeader(this.n, {super.key});
  final int n;
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final trigram = context.data.trigrams[n - 1];
    return Row(
      children: [
        ElementIcon(context.data.element(n), size: 46),
        gutter,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading('$n · ${t.name(n)}'),
              Caption(t.profile(n)['archetype']),
            ],
          ),
        ),
        if (trigram != null)
          Semantics(
            label: '${t('trigram')} ${t.name(n)}',
            excludeSemantics: true,
            child: Text(
              trigram,
              style: TextStyle(
                fontFamily: 'Trigrams',
                fontSize: 32,
                color: context.colors.primary,
              ),
            ),
          ),
      ],
    );
  }
}
