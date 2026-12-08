import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/day_key.dart';
import '../../data/providers.dart';
import '../common/skill_dot.dart';

const _maxDots = 4;

class MonthGrid extends ConsumerWidget {
  const MonthGrid({super.key, required this.month, required this.onDayTap});

  final DateTime month;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dots = ref.watch(monthDotsProvider(month)).value ?? const {};
    final skills = ref.watch(skillsByIdProvider).value ?? const {};
    final days = monthGridDays(month);
    final today = dateOnly(DateTime.now());
    final theme = Theme.of(context);
    final weekdayFmt = DateFormat.E();

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    weekdayFmt.format(days[i]),
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Column(
            children: [
              for (var w = 0; w < 6; w++)
                Expanded(
                  child: Row(
                    children: [
                      for (var d = 0; d < 7; d++)
                        Expanded(
                          child: _DayCell(
                            date: days[w * 7 + d],
                            inMonth: days[w * 7 + d].month == month.month,
                            isToday: days[w * 7 + d] == today,
                            colors: [
                              for (final id
                                  in dots[dayKey(days[w * 7 + d])] ??
                                      const <int>[])
                                if (skills[id] case final s?) Color(s.color),
                            ],
                            onTap: onDayTap,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.colors,
    required this.onTap,
  });

  final DateTime date;
  final bool inMonth;
  final bool isToday;
  final List<Color> colors;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = isToday
        ? scheme.onPrimary
        : inMonth
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: 0.35);

    return InkWell(
      key: ValueKey('day-${dayKey(date)}'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => onTap(date),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: isToday
                ? BoxDecoration(color: scheme.primary, shape: BoxShape.circle)
                : null,
            child: Text(
              '${date.day}',
              style: TextStyle(
                color: textColor,
                fontWeight: isToday ? FontWeight.bold : null,
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 6,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in colors.take(_maxDots))
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: SkillDot(
                      color: inMonth ? c : c.withValues(alpha: 0.4),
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
