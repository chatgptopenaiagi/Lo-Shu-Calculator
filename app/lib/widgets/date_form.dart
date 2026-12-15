import 'package:material_ui/material_ui.dart';

import '../core/session.dart';
import '../mathematics/annual.dart';
import '../mathematics/square.dart';
import 'layout.dart';

class DateForm extends StatefulWidget {
  const DateForm({super.key, required this.onSubmit, this.add = false});
  final ValueChanged<Person> onSubmit;
  final bool add;
  @override
  State<DateForm> createState() => _DateFormState();
}

class _DateFormState extends State<DateForm> {
  final name = TextEditingController(),
      day = TextEditingController(),
      month = TextEditingController(),
      year = TextEditingController();
  String? error;
  @override
  void dispose() {
    for (final c in [name, day, month, year]) {
      c.dispose();
    }
    super.dispose();
  }

  CivilDate? read() {
    try {
      return CivilDate.fields(year.text, month.text, day.text);
    } on FormatException {
      return null;
    }
  }

  void submit() {
    final date = read();
    final display = name.text.trim();
    if (date == null) {
      setState(() => error = 'invalidDate');
    } else if (display.runes.length > 80 ||
        RegExp(
          r'[\x00-\x1f\x7f\u202a-\u202e\u2066-\u2069\ufffe\uffff]',
        ).hasMatch(display)) {
      setState(() => error = 'badName');
    } else {
      setState(() => error = null);
      widget.onSubmit(Person(date, display));
      if (widget.add) {
        for (final c in [name, day, month, year]) {
          c.clear();
        }
        FocusManager.instance.primaryFocus?.unfocus();
      }
    }
  }

  Future<void> calendar() async {
    final today = CivilDate.today();
    final guess = int.tryParse(year.text);
    final m = int.tryParse(month.text);
    final suggested =
        read() ??
        CivilDate(
          guess != null && guess >= 1 && guess <= 9999 ? guess : today.year,
          m != null && m >= 1 && m <= 12 ? m : today.month,
          1,
        );
    final value = await showDialog<CivilDate>(
      context: context,
      builder: (_) => Calendar(suggested),
    );
    if (!mounted || value == null) return;
    day.text = '${value.day}';
    month.text = '${value.month}';
    year.text = '${value.year}';
    setState(() => error = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.words;
    Widget ordered(int index, Widget child) => FocusTraversalOrder(
      order: NumericFocusOrder(index.toDouble()),
      child: child,
    );
    Widget input(
      String key,
      TextEditingController control, {
      bool last = false,
    }) => TextField(
      key: Key(key),
      controller: control,
      enableIMEPersonalizedLearning: false,
      keyboardType: TextInputType.number,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(
        labelText: t(key),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 16,
        ),
      ),
      onSubmitted: last ? (_) => submit() : null,
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ordered(
            1,
            TextField(
              key: const Key('name'),
              controller: name,
              enableIMEPersonalizedLearning: false,
              enableSuggestions: false,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              maxLength: 80,
              decoration: InputDecoration(
                labelText: t('name'),
                counterText: '',
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(t('birthDate'), style: context.type.titleMedium),
              ),
              ordered(
                6,
                IconButton(
                  key: const Key('calendar'),
                  tooltip: t('calendar'),
                  onPressed: calendar,
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ),
            ],
          ),
          smallGap,
          LayoutBuilder(
            builder: (context, b) {
              final narrow = b.maxWidth < 282 * context.textScale;
              final fields = <Widget>[
                Expanded(flex: 3, child: ordered(2, input('day', day))),
                const SizedBox(width: 10),
                Expanded(flex: 3, child: ordered(3, input('month', month))),
              ];
              final y = ordered(4, input('year', year, last: true));
              return narrow
                  ? Column(
                      children: [
                        Row(children: fields),
                        gap,
                        y,
                      ],
                    )
                  : Row(
                      children: [
                        ...fields,
                        const SizedBox(width: 10),
                        Expanded(flex: 4, child: y),
                      ],
                    );
            },
          ),
          smallGap,
          Text(t('civilHelp'), style: context.type.bodyMedium),
          if (error != null) ...[smallGap, Note(t(error!), error: true)],
          gap,
          ordered(
            5,
            FilledButton.icon(
              key: Key(widget.add ? 'add' : 'calculate'),
              onPressed: submit,
              icon: Icon(
                widget.add ? Icons.person_add_alt : Icons.auto_awesome_outlined,
              ),
              label: Text(
                t(widget.add ? 'add' : 'calculate'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Explicit month and year avoid native pickers that clip early years or use
/// two-digit pivots. A full grid fits typical phones, with scrolling at large scales.
class Calendar extends StatefulWidget {
  const Calendar(this.initial, {super.key});
  final CivilDate initial;
  @override
  State<Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  late final year = TextEditingController(text: '${widget.initial.year}');
  late int month = widget.initial.month;

  @override
  void dispose() {
    year.dispose();
    super.dispose();
  }

  void step(int y, int delta) {
    setState(() {
      month += delta;
      if (month == 0) {
        month = 12;
        year.text = '${y - 1}';
      }
      if (month == 13) {
        month = 1;
        year.text = '${y + 1}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.words;
    final y = int.tryParse(year.text) ?? 0;
    final valid =
        RegExp(r'^[0-9]{1,4}$').hasMatch(year.text) && y > 0 && y <= 9999;
    final start = valid ? CivilDate(y, month, 1).weekday : 0;
    final days = valid ? monthDays(y, month) : 0;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 7, vertical: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Heading(t('calendar')),
              gap,
              TextField(
                key: const Key('calendar-year'),
                controller: year,
                enableIMEPersonalizedLearning: false,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: t('shortYear'),
                  errorText: valid ? null : t('invalidCalendarYear'),
                ),
              ),
              smallGap,
              Row(
                children: [
                  IconButton(
                    onPressed: !valid || y == 1 && month == 1
                        ? null
                        : () => step(y, -1),
                    tooltip: t('previousMonth'),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: DropdownButton<int>(
                      value: month,
                      isExpanded: true,
                      alignment: Alignment.center,
                      onChanged: (v) {
                        if (v != null) setState(() => month = v);
                      },
                      items: [
                        for (var i = 1; i <= 12; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text(
                              t.months[i - 1],
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: !valid || y == 9999 && month == 12
                        ? null
                        : () => step(y, 1),
                    tooltip: t('nextMonth'),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              if (valid) ...[
                Row(
                  children: [
                    for (final wd in t.weekdays)
                      Expanded(child: Center(child: Caption(wd))),
                  ],
                ),
                for (var r = 0; r < (start + days + 6) ~/ 7; r++)
                  Row(
                    children: [
                      for (var c = 0; c < 7; c++)
                        Expanded(
                          child: dayCell(
                            context,
                            y,
                            r * 7 + c - start + 1,
                            days,
                          ),
                        ),
                    ],
                  ),
              ],
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t('cancel')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget dayCell(BuildContext context, int y, int day, int days) {
    if (day < 1 || day > days) return const SizedBox.shrink();
    final date = CivilDate(y, month, day);
    return Semantics(
      label: context.words.date(date),
      button: true,
      excludeSemantics: true,
      onTap: () => Navigator.pop(context, date),
      child: TextButton(
        key: Key('pick-$day'),
        onPressed: () => Navigator.pop(context, date),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 48),
          backgroundColor: date.compareTo(widget.initial) == 0
              ? context.colors.primaryContainer
              : null,
        ),
        child: FittedBox(fit: BoxFit.scaleDown, child: Text('$day')),
      ),
    );
  }
}
