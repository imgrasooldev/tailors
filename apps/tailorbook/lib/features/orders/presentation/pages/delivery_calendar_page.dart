import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../l10n/l10n.dart';
import '../calendar/delivery_calendar_cubit.dart';
import '../widgets/order_actions.dart';
import '../widgets/order_card.dart';

/// Month view of delivery dates. Each day shows how many orders are due,
/// red when something is late and a dot when the day is busy, so new
/// bookings can go to a quieter day.
class DeliveryCalendarPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<DeliveryCalendarCubit>().state;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.calendarTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: !state.isLoaded
              ? const LoadingView()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Space.md,
                    0,
                    Space.md,
                    Space.xxl,
                  ),
                  children: [
                    _MonthBar(month: state.month),
                    const _WeekdayRow(),
                    Space.gapXs,
                    _MonthGrid(state: state),
                    Space.gapSm,
                    const _Legend(),
                    Space.gapLg,
                    _DayHeader(state: state),
                    Space.gapSm,
                    if (state.selectedOrders.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.lg),
                        child: Text(
                          l10n.calendarNothingDue,
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      for (final order in state.selectedOrders) ...[
                        OrderCard(
                          order: order,
                          now: state.today,
                          onTap: () => context.push(AppRoutes.order(order.id)),
                          onWhatsApp: () => sendQuickWhatsApp(context, order),
                        ),
                        Space.gapSm,
                      ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const new({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<DeliveryCalendarCubit>();
    final title = MaterialLocalizations.of(context).formatMonthYear(month);
    return Row(
      children: [
        IconButton(
          tooltip: l10n.calendarPrevMonth,
          onPressed: () => cubit.shiftMonth(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
        ),
        IconButton(
          tooltip: l10n.calendarNextMonth,
          onPressed: () => cubit.shiftMonth(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final first = labels.firstDayOfWeekIndex;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Text(
              labels.narrowWeekdays[(first + i) % 7],
              textAlign: TextAlign.center,
              style: context.text.labelMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const new({required this.state});

  final DeliveryCalendarState state;

  @override
  Widget build(BuildContext context) {
    final month = state.month;
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    // DateTime.weekday: Monday 1 … Sunday 7; the index above: Sunday 0.
    final lead = (month.weekday % 7 - first) % 7;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cells = ((lead + daysInMonth + 6) ~/ 7) * 7;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: Space.xs,
        crossAxisSpacing: Space.xs,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        final dayNumber = index - lead + 1;
        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return const SizedBox.shrink();
        }
        final day = DateTime(month.year, month.month, dayNumber);
        return _DayCell(
          day: day,
          load: state.loadOn(day),
          isToday: day == state.today,
          isSelected: day == state.selected,
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const new({
    required this.day,
    required this.load,
    required this.isToday,
    required this.isSelected,
  });

  final DateTime day;
  final DayLoad load;
  final bool isToday;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badge = load.late
        ? colors.error
        : load.express
        ? colors.tertiary
        : colors.primary;
    final onBadge = load.late
        ? colors.onError
        : load.express
        ? colors.onTertiary
        : colors.onPrimary;
    return Material(
      key: Key('calendar-day-${day.day}'),
      color: isSelected ? colors.primaryContainer : colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: Corners.mdBorder,
        side: isToday
            ? BorderSide(color: colors.primary, width: 2)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.read<DeliveryCalendarCubit>().select(day),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${day.day}',
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: isToday ? FontWeight.w800 : null,
                      color: isSelected ? colors.onPrimaryContainer : null,
                    ),
                  ),
                  const SizedBox(height: Space.xs),
                  if (load.orders > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                      decoration: BoxDecoration(
                        color: badge,
                        borderRadius: Corners.smBorder,
                      ),
                      child: Text(
                        '${load.orders}',
                        textAlign: TextAlign.center,
                        style: context.text.labelSmall?.copyWith(
                          color: onBadge,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ),
            if (load.isBusy)
              PositionedDirectional(
                top: Space.xs,
                end: Space.xs,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.palette.warning,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(Color color, String label, {bool dot = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dot ? 8 : 14,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: Corners.smBorder,
          ),
        ),
        const SizedBox(width: Space.xs),
        Text(label, style: context.text.labelSmall),
      ],
    );
    return Wrap(
      spacing: Space.md,
      runSpacing: Space.xs,
      children: [
        item(context.colors.primary, l10n.calendarDayOrders(1)),
        item(context.colors.error, l10n.calendarLegendLate),
        item(context.colors.tertiary, l10n.orderExpress),
        item(context.palette.warning, l10n.calendarLegendBusy, dot: true),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const new({required this.state});

  final DeliveryCalendarState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final load = state.loadOn(state.selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.shop.weekdayDate(state.selected),
          style: context.text.titleMedium,
        ),
        if (load.orders > 0)
          Text(
            load.isBusy
                ? l10n.calendarBusyDay(load.pieces)
                : l10n.calendarDayOrders(load.orders),
            style: context.text.bodySmall?.copyWith(
              color: load.isBusy
                  ? context.palette.warning
                  : context.colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
