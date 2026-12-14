import 'package:flutter/material.dart';

import '../presenters/calendar_presenter.dart';

// Adapted from HonkShoo's locale-aware month grid and separate today/selection markers.
class CalendarMonthGrid extends StatelessWidget {
  const CalendarMonthGrid({super.key, required this.presenter});
  final CalendarPresenter presenter;

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final month = presenter.displayedMonth;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final firstWeekday = labels.firstDayOfWeekIndex;
    final leadingDays = (month.weekday % 7 - firstWeekday + 7) % 7;
    final cellCount = ((leadingDays + days + 6) ~/ 7) * 7;
    return Column(
      children: [
        Row(
          children: List.generate(
            7,
            (index) => Expanded(
              child: Center(
                child: Text(labels.narrowWeekdays[(firstWeekday + index) % 7]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 52,
          ),
          itemCount: cellCount,
          itemBuilder: (context, index) {
            final number = index - leadingDays + 1;
            if (number < 1 || number > days) return const SizedBox.shrink();
            final day = DateTime(month.year, month.month, number);
            final selected = DateUtils.isSameDay(day, presenter.selectedDate);
            final today = DateUtils.isSameDay(day, DateTime.now());
            final count = presenter.interviewsOn(day).length;
            return Semantics(
              selected: selected,
              label:
                  '${labels.formatFullDate(day)}, $count interviews${today ? ', today' : ''}',
              excludeSemantics: true,
              child: TextButton(
                onPressed: () => presenter.selectDay(day),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: selected
                      ? colors.onPrimary
                      : colors.onSurface,
                ),
                child: Container(
                  width: 42,
                  height: 48,
                  decoration: BoxDecoration(
                    color: selected ? colors.primary : null,
                    borderRadius: BorderRadius.circular(16),
                    border: today
                        ? Border.all(color: colors.primary, width: 2)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        labels.formatDecimal(number),
                        style: TextStyle(
                          fontWeight: today
                              ? FontWeight.bold
                              : FontWeight.normal,
                          decoration: today ? TextDecoration.underline : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: count == 0
                              ? null
                              : selected
                              ? colors.onPrimary
                              : colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
