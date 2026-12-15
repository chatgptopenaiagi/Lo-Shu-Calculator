import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/catalog.dart';
import '../core/session.dart';
import '../screens/settings.dart';

void openScreen(BuildContext context, Widget page) {
  FocusManager.instance.primaryFocus?.unfocus();
  final still = context.still;
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => page,
      transitionDuration: still
          ? Duration.zero
          : const Duration(milliseconds: 210),
      reverseTransitionDuration: still
          ? Duration.zero
          : const Duration(milliseconds: 140),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

void returnHome(BuildContext context) =>
    Navigator.of(context).popUntil((route) => route.isFirst);

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

const gap = SizedBox(height: 16);
const smallGap = SizedBox(height: 8);
const bigGap = SizedBox(height: 26);
const gutter = SizedBox(width: 16);

/// A constrained canvas keeps paragraphs readable and avoids an inner scrollbar.
class Frame extends StatelessWidget {
  const Frame({
    super.key,
    required this.body,
    this.title,
    this.settings = false,
    this.home = false,
    this.width = 1152,
  });
  final Widget body;
  final String? title;
  final bool home, settings;
  final double width;
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _Night(context.state.dark)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1250),
                    child: _Bar(home: home, settings: settings),
                  ),
                ),
                Divider(
                  height: 1,
                  color: context.colors.outlineVariant.withValues(alpha: .45),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, b) {
                      final side = b.maxWidth < 520 ? 16.0 : 32.0;
                      return SingleChildScrollView(
                        primary: true,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          side,
                          b.maxWidth < 650 ? 17 : 28,
                          side,
                          36,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: width),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (title != null) ...[
                                  Heading(t(title!), large: true),
                                  gap,
                                ],
                                body,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.home, required this.settings});
  final bool home, settings;
  @override
  Widget build(BuildContext context) {
    final t = context.words;
    return LayoutBuilder(
      builder: (context, b) {
        final narrow = b.maxWidth < 610 * context.textScale;
        final tiny = b.maxWidth < 410 * context.textScale;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: narrow ? 5 : 21,
            vertical: narrow ? 5 : 9,
          ),
          child: Row(
            children: [
              if (!home)
                IconButton(
                  tooltip: t('back'),
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.maybePop(context),
                ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: home ? null : () => returnHome(context),
                    child: Semantics(
                      label: home ? appName : t('home'),
                      excludeSemantics: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(logoPath, height: narrow ? 40 : 48),
                            if (!tiny || home) ...[
                              SizedBox(width: narrow ? 7 : 13),
                              Flexible(
                                child: Text(
                                  tiny && b.maxWidth < 355 * context.textScale
                                      ? 'Lo Shu'
                                      : appName,
                                  style: narrow
                                      ? context.type.titleLarge
                                      : context.type.headlineSmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (narrow)
                PopupMenuButton<String>(
                  key: const Key('language'),
                  tooltip: t('language'),
                  initialValue: t.code,
                  onSelected: context.state.changeLanguage,
                  itemBuilder: (_) => [
                    for (final e in languages.entries)
                      PopupMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 52,
                      minHeight: 48,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.language, size: 19),
                        const SizedBox(width: 4),
                        Text(
                          t.code.toUpperCase(),
                          style: context.type.labelLarge,
                        ),
                        const Icon(Icons.expand_more, size: 17),
                      ],
                    ),
                  ),
                )
              else
                const LanguageSwitch(),
              if (!tiny)
                IconButton(
                  tooltip: t(context.state.dark ? 'light' : 'dark'),
                  icon: Icon(
                    context.state.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  onPressed: () {
                    final s = context.state;
                    s.update(() => s.dark = !s.dark);
                  },
                ),
              if (!settings)
                IconButton(
                  key: const Key('settings'),
                  tooltip: t('settings'),
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => openScreen(context, const SettingsPage()),
                ),
            ],
          ),
        );
      },
    );
  }
}

class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 2,
    children: [
      for (final entry in languages.entries)
        Tooltip(
          message: entry.value,
          child: Semantics(
            selected: context.words.code == entry.key,
            child: TextButton(
              key: Key('lang-${entry.key}'),
              style: TextButton.styleFrom(
                backgroundColor: context.words.code == entry.key
                    ? context.colors.primaryContainer
                    : Colors.transparent,
                foregroundColor: context.words.code == entry.key
                    ? context.colors.primary
                    : context.colors.onSurfaceVariant,
              ),
              onPressed: () => context.state.changeLanguage(entry.key),
              child: Text(entry.key.toUpperCase()),
            ),
          ),
        ),
    ],
  );
}

class _Night extends CustomPainter {
  _Night(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Some Mesa software renderers mishandle large circles crossing
    // the canvas edge. A solid sky and short paths keep this detail crisp.
    final sky = RadialGradient(
      center: const Alignment(-.7, -.85),
      radius: 1.55,
      colors: dark
          ? const [Color(0xff133252), Color(0xff09182c), Color(0xff06101f)]
          : const [Color(0xfffff9ed), Color(0xfffaf4e8), Color(0xffe6e9e3)],
    );
    final background = Paint();
    if (Platform.isLinux) {
      background.color = dark
          ? const Color(0xff09182c)
          : const Color(0xfffaf4e8);
    } else {
      background.shader = sky.createShader(rect);
    }
    canvas.drawRect(rect, background);
    final rand = math.Random(33);
    final ink = Paint();
    for (var i = 0; i < 130; i++) {
      ink.color = (dark ? Colors.white : Colors.brown).withValues(
        alpha: rand.nextDouble() * (dark ? 0.36 : .16),
      );
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        rand.nextDouble() * 1.25,
        ink,
      );
    }
    ink
      ..color = (dark ? const Color(0xffe2b872) : const Color(0xff795419))
          .withValues(alpha: .085)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9;
    void ring(Offset center, double radius) {
      if (!Platform.isLinux) {
        canvas.drawCircle(center, radius, ink);
        return;
      }
      final path = Path()..moveTo(center.dx + radius, center.dy);
      for (var i = 1; i < 160; i++) {
        final angle = math.pi * i / 80;
        path.lineTo(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
      }
      canvas.drawPath(path..close(), ink);
    }

    for (var i = 0; i < 10; i++) {
      ring(Offset(size.width + 28, size.height * .85), 110 + i * 13);
      ring(Offset(-52, size.height * .4), 120 + i * 15);
    }
  }

  @override
  bool shouldRepaint(_Night old) => dark != old.dark;
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.pad = 22,
    this.accent = false,
  });
  final Widget child;
  final double pad;
  final bool accent;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(
        MediaQuery.sizeOf(context).width < 520 ? math.min(15, pad) : pad,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: colors.surfaceContainer.withValues(alpha: .96),
        border: Border.all(
          color: (accent ? colors.primary : colors.outlineVariant).withValues(
            alpha: accent ? 0.66 : .65,
          ),
        ),
        boxShadow: Platform.isLinux
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: context.state.dark ? 0.16 : .05,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.large = false});
  final String text;
  final bool large;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: large ? context.type.headlineLarge : context.type.headlineSmall,
    ),
  );
}

class Caption extends StatelessWidget {
  const Caption(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.type.bodySmall);
}

class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: context.type.labelLarge?.copyWith(
      color: context.colors.primary,
      fontSize: 13.5,
      letterSpacing: 1.55,
    ),
  );
}

class FlowPair extends StatelessWidget {
  const FlowPair(
    this.first,
    this.second, {
    super.key,
    this.breakAt = 780,
    this.left = 1,
    this.right = 1,
    this.center = false,
  });
  final Widget first, second;
  final double breakAt;
  final int left, right;
  final bool center;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, b) {
      if (b.maxWidth < breakAt * context.textScale.clamp(1, 1.8)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, gap, second],
        );
      }
      return Row(
        crossAxisAlignment: center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Expanded(flex: left, child: first),
          const SizedBox(width: 24),
          Expanded(flex: right, child: second),
        ],
      );
    },
  );
}

class ActionLink extends StatelessWidget {
  const ActionLink(
    this.label,
    this.icon,
    this.action, {
    super.key,
    this.primary = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback? action;
  final bool primary;
  @override
  Widget build(BuildContext context) => primary
      ? FilledButton.icon(
          onPressed: action,
          icon: Icon(icon),
          label: Text(label, textAlign: TextAlign.center),
        )
      : OutlinedButton.icon(
          onPressed: action,
          icon: Icon(icon, size: 20),
          label: Text(label, textAlign: TextAlign.center),
        );
}

class ActionsRow extends StatelessWidget {
  const ActionsRow(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}

class Note extends StatelessWidget {
  const Note(
    this.text, {
    super.key,
    this.icon = Icons.info_outline,
    this.error = false,
  });
  final String text;
  final IconData icon;
  final bool error;
  @override
  Widget build(BuildContext context) {
    final ink = error ? context.colors.error : context.colors.secondary;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: ink, size: 21),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                text,
                style: context.type.bodyMedium?.copyWith(
                  color: error ? ink : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ElementIcon extends StatelessWidget {
  const ElementIcon(this.element, {super.key, this.size = 36});
  final String element;
  final double size;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icons/$element.png',
    width: size,
    height: size,
    color: context.colors.primary,
    semanticLabel: context.words.label(element),
  );
}

class Fact extends StatelessWidget {
  const Fact(this.label, this.value, {super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Wrap(
      spacing: 10,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: context.type.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Text(value, style: context.type.titleMedium),
      ],
    ),
  );
}

class Art extends StatelessWidget {
  const Art(this.n, {super.key, this.aspect = 1.5});
  final int n;
  final double aspect;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: AspectRatio(
      aspectRatio: aspect,
      child: Image.asset(
        illustration(n),
        fit: BoxFit.cover,
        semanticLabel: context.words.name(n),
      ),
    ),
  );
}
