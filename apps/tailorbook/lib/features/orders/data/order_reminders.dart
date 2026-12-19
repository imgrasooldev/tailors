import 'package:kit_core/kit_core.dart';

import '../../../core/domain/entities/order.dart';
import '../../../core/presentation/routes.dart';

/// Delivery reminders on the device: one local notification per open order,
/// the day before it is due, at the shop's reminder hour. Works with the app
/// closed and with no internet.
class OrderReminders {
  new({required this._notifier, required this._clock, required this._prefs});

  final Notifier _notifier;
  final Clock _clock;
  final PreferencesStore _prefs;

  static const _askedKey = 'orders.reminder_permission_asked';

  /// Stable notification id for an order (FNV-1a over the id), so
  /// rescheduling replaces the old reminder instead of adding one.
  static int idFor(String orderId) {
    var hash = 0x811c9dc5;
    for (final unit in orderId.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  /// When the reminder for [order] fires, or `null` if it should not.
  DateTime? fireTime(Order order, {required int reminderHour}) {
    if (!order.status.isOpen) return null;
    final due = order.dueAt.toLocal();
    final at = DateTime(due.year, due.month, due.day - 1, reminderHour);
    return at.isAfter(_clock.nowUtc().toLocal()) ? at : null;
  }

  /// Schedules (or replaces / cancels) the reminder for [order]. Never
  /// throws: a reminder is a nicety and must not break saving.
  Future<void> sync(
    Order order, {
    required int reminderHour,
    required String title,
    required String body,
  }) async {
    try {
      final id = idFor(order.id);
      final at = fireTime(order, reminderHour: reminderHour);
      if (at == null) {
        await _notifier.cancel(id);
        return;
      }
      await _notifier.schedule(
        id: id,
        at: at,
        title: title,
        body: body,
        payload: AppRoutes.order(order.id),
      );
    } on Object {
      // Platform refused (no permission, exact alarms off…): skip quietly.
    }
  }

  Future<void> cancel(String orderId) async {
    try {
      await _notifier.cancel(idFor(orderId));
    } on Object {
      // Nothing scheduled, or the platform has no notifications.
    }
  }

  /// Whether the app should explain and ask for notification permission
  /// now: not granted yet, and not asked before.
  Future<bool> shouldAskPermission() async {
    if (await _prefs.getBool(_askedKey) ?? false) return false;
    return !await _notifier.hasPermission();
  }

  /// Asks the system once; remembers that it asked.
  Future<bool> requestPermission() async {
    await _prefs.setBool(_askedKey, value: true);
    return await _notifier.requestPermission();
  }

  Future<void> markAsked() => _prefs.setBool(_askedKey, value: true);
}
