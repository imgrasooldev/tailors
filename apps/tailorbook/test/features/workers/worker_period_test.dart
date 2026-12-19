import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/features/workers/presentation/detail/worker_period.dart';

void main() {
  group('weeks run Monday to Sunday, local time', () {
    test('late Sunday night is still this week', () {
      final (from, to) = WorkerPeriod.thisWeek.range(
        DateTime(2026, 12, 20, 23, 59),
      );
      expect(from!.toLocal(), DateTime(2026, 12, 14));
      expect(to!.toLocal(), DateTime(2026, 12, 21));
    });

    test('Monday midnight starts a new week', () {
      final (from, to) = WorkerPeriod.thisWeek.range(DateTime(2026, 12, 21));
      expect(from!.toLocal(), DateTime(2026, 12, 21));
      expect(to!.toLocal(), DateTime(2026, 12, 28));
    });

    test('last week ends where this week starts, across a month', () {
      final (from, to) = WorkerPeriod.lastWeek.range(DateTime(2026, 12, 2));
      expect(from!.toLocal(), DateTime(2026, 11, 23));
      expect(to!.toLocal(), DateTime(2026, 11, 30));
    });

    test('a week across the new year', () {
      final (from, to) = WorkerPeriod.thisWeek.range(DateTime(2027, 1, 1, 10));
      expect(from!.toLocal(), DateTime(2026, 12, 28));
      expect(to!.toLocal(), DateTime(2027, 1, 4));
    });
  });

  test('this month rolls over the year', () {
    final (from, to) = WorkerPeriod.thisMonth.range(DateTime(2026, 12, 31, 22));
    expect(from!.toLocal(), DateTime(2026, 12));
    expect(to!.toLocal(), DateTime(2027));
  });

  test('all time has no bounds', () {
    expect(WorkerPeriod.all.range(DateTime(2026)), (null, null));
  });

  test('boundaries are UTC instants', () {
    final (from, _) = WorkerPeriod.thisWeek.range(DateTime(2026, 12, 20));
    expect(from!.isUtc, isTrue);
  });
}
