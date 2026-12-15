import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/catalog.dart';
import '../core/session.dart';
import '../widgets/date_form.dart';
import '../widgets/layout.dart';
import 'compare.dart';
import 'explorer.dart';
import 'profile.dart';
import 'square.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final session = context.state;
    return Frame(
      home: true,
      body: LayoutBuilder(
        builder: (context, b) {
          final wide = b.maxWidth >= 830 * context.textScale.clamp(1, 1.35);
          final form = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  t('discover'),
                  style: wide
                      ? context.type.displaySmall
                      : context.type.headlineMedium,
                ),
              ),
              SizedBox(height: wide ? 24 : 19),
              DateForm(
                onSubmit: (p) {
                  session.update(() => session.current = p);
                  openScreen(context, ProfilePage(p.number, person: p));
                },
              ),
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  color: context.colors.surfaceContainer,
                  border: Border.all(
                    color: context.colors.primary.withValues(alpha: .42),
                  ),
                  boxShadow: Platform.isLinux
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .17),
                            offset: const Offset(0, 12),
                            blurRadius: 28,
                          ),
                        ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: wide
                        ? Stack(
                            children: [
                              Positioned.fill(
                                right: null,
                                child: SizedBox(
                                  width: (b.maxWidth - 2) * .53,
                                  child: const _Panorama(),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FractionallySizedBox(
                                  widthFactor: .47,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: b.maxWidth < 1000 ? 26 : 39,
                                      vertical: 32,
                                    ),
                                    child: Center(child: form),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: (b.maxWidth * .38).clamp(115, 245),
                                child: const _Panorama(),
                              ),
                              Padding(
                                padding: EdgeInsets.all(
                                  b.maxWidth < 440 ? 18 : 28,
                                ),
                                child: form,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              SizedBox(height: wide ? 24 : 16),
              const NavigationTiles(),
              gap,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: context.colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 7),
                  Flexible(child: Caption(t('offline'))),
                ],
              ),
              if (session.current != null) ...[
                smallGap,
                Center(
                  child: TextButton.icon(
                    onPressed: () => openScreen(
                      context,
                      ProfilePage(
                        session.current!.number,
                        person: session.current,
                      ),
                    ),
                    icon: const Icon(Icons.history),
                    label: Text(t('personalOpen')),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Panorama extends StatelessWidget {
  const _Panorama();
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        illustration(8),
        fit: BoxFit.cover,
        alignment: const Alignment(.22, -.55),
        semanticLabel: context.words.name(8),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x2507182b), Colors.transparent, Color(0x4006182b)],
          ),
        ),
      ),
      Positioned.fill(
        child: IgnorePointer(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x99fed998)),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class NavigationTiles extends StatelessWidget {
  const NavigationTiles({super.key});
  @override
  Widget build(BuildContext context) {
    final items = <({String key, IconData icon, Widget page})>[
      (key: 'numbers', icon: Icons.grid_view_rounded, page: const AllNumbers()),
      (key: 'square', icon: Icons.apps_rounded, page: const SquarePage()),
      (
        key: 'compare',
        icon: Icons.people_alt_outlined,
        page: const ComparePage(),
      ),
      (
        key: 'years',
        icon: Icons.all_inclusive_rounded,
        page: const YearExplorer(),
      ),
    ];
    return LayoutBuilder(
      builder: (context, b) {
        final effective = b.maxWidth / context.textScale;
        final cols = effective >= 880
            ? 4
            : effective >= 265
            ? 2
            : 1;
        final compact = effective < 740;
        final width = (b.maxWidth - (cols - 1) * 12) / cols;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: Material(
                  color: context.colors.surfaceContainer,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: context.colors.outlineVariant),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key(item.key),
                    onTap: () => openScreen(context, item.page),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 18,
                        vertical: 18,
                      ),
                      child: compact
                          ? Column(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 28,
                                  color: context.colors.primary,
                                ),
                                smallGap,
                                SizedBox(
                                  height: 54 * context.textScale,
                                  child: Center(
                                    child: Text(
                                      context.words(item.key),
                                      textAlign: TextAlign.center,
                                      style: context.type.labelLarge,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 30,
                                  color: context.colors.primary,
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: 49 * context.textScale,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        context.words(item.key),
                                        style: context.type.titleMedium,
                                      ),
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 19,
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
