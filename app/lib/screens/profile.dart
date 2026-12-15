import 'package:material_ui/material_ui.dart';

import '../core/catalog.dart';
import '../core/session.dart';
import '../mathematics/annual.dart';
import '../mathematics/square.dart';
import '../widgets/grid.dart';
import '../widgets/layout.dart';
import '../widgets/report_actions.dart';
import 'compare.dart';
import 'explorer.dart';
import 'square.dart';

class AllNumbers extends StatelessWidget {
  const AllNumbers({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    return Frame(
      title: 'numbers',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('interpretation')),
          gap,
          LayoutBuilder(
            builder: (context, b) {
              final cols = (b.maxWidth / (305 * context.textScale))
                  .floor()
                  .clamp(1, 3);
              final width = (b.maxWidth - (cols - 1) * 16) / cols;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (var n = 1; n <= 9; n++)
                    SizedBox(
                      width: width,
                      child: Material(
                        color: context.colors.surfaceContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: context.state.current?.number == n
                                ? context.colors.primary
                                : context.colors.outlineVariant,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: Key('profile-$n'),
                          onTap: () => openScreen(context, ProfilePage(n)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AspectRatio(
                                aspectRatio: 1.9,
                                child: Ink.image(
                                  image: AssetImage(illustration(n)),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: SymbolHeader(n),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          gap,
          ActionLink(
            t('elements'),
            Icons.spa_outlined,
            () => openScreen(context, const ElementsPage()),
          ),
          gap,
          Caption(t('disclaimer')),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage(this.number, {super.key, this.person, this.year});
  final int number;
  final Person? person;
  final Year? year;

  Widget identity(BuildContext context) {
    final t = context.words;
    final n = number;
    final profile = t.profile(n);
    final data = context.data;
    final day = person?.date;
    return Panel(
      accent: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (person != null && person!.name.isNotEmpty) ...[
            Text(person!.name, style: context.type.titleMedium),
            smallGap,
          ],
          Row(
            children: [
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.primary,
                ),
                child: FittedBox(
                  child: Text(
                    '$n',
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 52,
                      color: context.colors.onPrimary,
                    ),
                  ),
                ),
              ),
              gutter,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Heading(t.name(n), large: true),
                    Text(profile['archetype'], style: context.type.titleMedium),
                  ],
                ),
              ),
            ],
          ),
          gap,
          if (day != null) ...[
            Fact(t('birthDate'), t.date(day)),
            Fact(t('adjusted'), '${day.adjusted}'),
          ],
          Fact(t('element'), t.label(data.element(n))),
          Fact(t('trigram'), data.trigrams[n - 1] ?? t('none')),
          Fact(t('direction'), profile['direction']),
          Fact(t('family'), profile['family']),
          if (person != null) ...[smallGap, ReportActions(person!)],
        ],
      ),
    );
  }

  Widget calculation(BuildContext context, CivilDate day) {
    final t = context.words;
    final y = day.principalYear;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Kicker(t('calculation')),
          smallGap,
          Text(
            '${t.date(day)}  →  ${day.adjusted}  →  $number',
            style: context.type.headlineSmall,
          ),
          smallGap,
          Text(t(day.year == day.adjusted ? 'currentYear' : 'previousYear')),
          if (day.adjusted == 0) ...[smallGap, Text(t('zero'))],
          gap,
          Text(
            y.modular,
            style: context.type.titleMedium?.copyWith(
              color: context.colors.secondary,
            ),
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            key: const Key('steps'),
            title: Text(t('steps')),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t('digitMethod')),
              gap,
              for (final step in y.steps)
                Text(step, style: context.type.titleMedium),
              gap,
              const Text(formula),
              smallGap,
              Text(t('modulo')),
              gap,
            ],
          ),
          Caption(t('boundary')),
        ],
      ),
    );
  }

  Widget section(BuildContext context, String key) {
    final t = context.words;
    return Padding(
      padding: const EdgeInsets.only(bottom: 21),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading(t(key)),
          smallGap,
          if (key == 'strengths' || key == 'challenges')
            Wrap(
              spacing: 8,
              runSpacing: 7,
              children: [
                for (final item in t.profile(number)[key])
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: key == 'strengths'
                          ? context.colors.secondaryContainer
                          : context.colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(item),
                  ),
              ],
            )
          else
            Text(t.section(number, key), style: context.type.bodyLarge),
        ],
      ),
    );
  }

  Widget explore(BuildContext context) {
    final t = context.words;
    final data = context.data;
    final y =
        person?.date.principalYear ?? year ?? Year('${2000 + 9 - number}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Heading(t('position')),
              smallGap,
              Text(t.cell(data.square, number)),
              gap,
              LoGrid(
                square: data.square,
                selected: number,
                opposite: true,
                onTap: (n) => openScreen(context, SquarePage(number: n)),
              ),
              gap,
              Fact(
                t('opposite'),
                Square.equation([number, data.square.opposite(number)]),
              ),
              ActionLink(
                t('openSquare'),
                Icons.apps,
                () => openScreen(context, SquarePage(number: number)),
              ),
              smallGap,
              ActionLink(
                t('elements'),
                Icons.spa_outlined,
                () => openScreen(
                  context,
                  ElementsPage(initial: data.element(number)),
                ),
              ),
            ],
          ),
        ),
        gap,
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Heading(t('cycle')),
              smallGap,
              const Text(periodicity),
              gap,
              Kicker(t('sameYears')),
              smallGap,
              if (y.text.length < 90)
                Text(y.cycle.join('  ·  '), style: context.type.titleMedium)
              else
                Caption(t('shortened')),
              smallGap,
              Caption(t('yearNote')),
              gap,
              ActionLink(
                t('years'),
                Icons.all_inclusive,
                () => openScreen(context, YearExplorer(initial: y.text)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final day = person?.date;
    final future = day != null && day.compareTo(CivilDate.today()) > 0;
    return Frame(
      title: day == null
          ? 'description'
          : future
          ? 'hypReport'
          : 'report',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (future) ...[Note(t('future')), gap],
          FlowPair(
            Art(number),
            identity(context),
            left: 11,
            right: 10,
            center: true,
          ),
          if (day != null) ...[gap, calculation(context, day)],
          bigGap,
          Text(t('interpretation')),
          gap,
          FlowPair(
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final key in t.sections.take(6)) section(context, key),
                ],
              ),
            ),
            explore(context),
            left: 3,
            right: 2,
            breakAt: 835,
          ),
          gap,
          FlowPair(
            Panel(
              child: Column(
                children: [
                  for (final k in t.sections.skip(6).take(4))
                    section(context, k),
                ],
              ),
            ),
            Panel(
              child: Column(
                children: [
                  for (final k in t.sections.skip(10)) section(context, k),
                ],
              ),
            ),
          ),
          gap,
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Heading(t('context')),
                smallGap,
                Text(t('history')),
                smallGap,
                Text(t('attribution')),
                gap,
                Note(t('disclaimer')),
              ],
            ),
          ),
          gap,
          if (person != null) ...[ReportActions(person!), gap],
          ActionsRow([
            ActionLink(
              t('again'),
              Icons.refresh,
              () => returnHome(context),
              primary: true,
            ),
            ActionLink(
              t('numbers'),
              Icons.grid_view_rounded,
              () => openScreen(context, const AllNumbers()),
            ),
            ActionLink(
              t('compare'),
              Icons.people_alt_outlined,
              () => openScreen(context, const ComparePage()),
            ),
            ActionLink(
              t('home'),
              Icons.home_outlined,
              () => returnHome(context),
            ),
          ]),
        ],
      ),
    );
  }
}
