import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/features/orders/data/order_reminders.dart';

import 'orders_test_harness.dart';

void main() {
  late OrdersHarness h;
  late FakeNotifier notifier;
  late OrderReminders reminders;

  setUp(() {
    h = OrdersHarness();
    notifier = FakeNotifier();
    reminders = OrderReminders(
      notifier: notifier,
      clock: h.clock,
      prefs: InMemoryPreferencesStore(),
    );
  });
  tearDown(() => h.close());

  test('fires the day before delivery at the reminder hour', () async {
    final order = await h.order();
    final at = reminders.fireTime(order, reminderHour: 10)!.toLocal();
    final due = order.dueAt.toLocal();
    expect(
      DateTime(at.year, at.month, at.day),
      DateTime(due.year, due.month, due.day - 1),
    );
    expect(at.hour, 10);
  });

  test('ids are stable and positive', () {
    expect(OrderReminders.idFor('abc'), OrderReminders.idFor('abc'));
    expect(OrderReminders.idFor('abc'), isNonNegative);
    expect(OrderReminders.idFor('abc'), isNot(OrderReminders.idFor('abd')));
  });

  test('asks for permission only once', () async {
    notifier.permission = false;
    expect(await reminders.shouldAskPermission(), isTrue);
    await reminders.markAsked();
    expect(await reminders.shouldAskPermission(), isFalse);
  });
}
