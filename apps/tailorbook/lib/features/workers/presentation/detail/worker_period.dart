/// The time windows a karigar's sheet can show. Weeks run Monday–Sunday in
/// the phone's local time, the way most workshops settle wages.
enum WorkerPeriod {
  thisWeek,
  lastWeek,
  thisMonth,
  all;

  /// `[from, to)` in UTC, or `(null, null)` for [all].
  ///
  /// Dates are built from calendar fields (not by adding hours), so a
  /// daylight-saving change never shifts a boundary off midnight.
  (DateTime?, DateTime?) range(DateTime now) {
    final local = now.toLocal();
    final monday = DateTime(
      local.year,
      local.month,
      local.day - (local.weekday - DateTime.monday),
    );
    DateTime days(int n) => DateTime(monday.year, monday.month, monday.day + n);
    return switch (this) {
      thisWeek => (monday.toUtc(), days(7).toUtc()),
      lastWeek => (days(-7).toUtc(), monday.toUtc()),
      thisMonth => (
        DateTime(local.year, local.month).toUtc(),
        DateTime(local.year, local.month + 1).toUtc(),
      ),
      all => (null, null),
    };
  }
}
