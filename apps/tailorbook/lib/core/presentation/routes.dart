/// Every URL in the app, in one place. Features navigate to each other only
/// through these, never by importing each other.
abstract final class AppRoutes {
  // Tabs
  static const home = '/home';
  static const customers = '/customers';
  static const orders = '/orders';
  static const workshop = '/workshop';
  static const more = '/settings';

  // Customers
  static const customerNew = '/customer/new';
  static const customerPattern = '/customer/:id';
  static const customerEditPattern = '/customer/:id/edit';
  static String customer(String id) => '/customer/$id';
  static String customerEdit(String id) => '/customer/$id/edit';

  /// New family member under [headId].
  static String familyMemberNew(String headId) =>
      '$customerNew?familyOf=$headId';

  // Measurements
  static const measurementNewPattern = '/measure/:customerId';
  static const measurementHistoryPattern = '/measure/:customerId/history';

  /// Take measurements. [garmentKey] preselects the garment; [fromId] starts
  /// from that older version ("copy previous").
  static String measurementNew(
    String customerId, {
    String? garmentKey,
    String? fromId,
  }) => Uri(
    path: '/measure/$customerId',
    queryParameters: {'garment': ?garmentKey, 'from': ?fromId},
  ).toString();

  static String measurementHistory(String customerId, String garmentKey) =>
      '/measure/$customerId/history?garment=$garmentKey';

  // Orders
  static const orderNewPath = '/order/new';
  static const orderPattern = '/order/:id';
  static const orderEditPattern = '/order/:id/edit';
  static String orderNew({String? customerId}) => Uri(
    path: orderNewPath,
    queryParameters: {'customer': ?customerId},
  ).toString();
  static String order(String id) => '/order/$id';

  /// Orders tab opened on one chip: `active`, `dueToday`, `ready`,
  /// `overdue`, `delivered`, `cancelled` or `all` (an `OrdersFilter` name).
  static String ordersFiltered(String filter) =>
      Uri(path: orders, queryParameters: {'filter': filter}).toString();

  /// Month view of delivery dates, with a count per day.
  static const deliveryCalendar = '/calendar';
  static String orderEdit(String id) => '/order/$id/edit';

  // Settings / business
  static const businessProfile = '/settings/business';
  static const garmentLibrary = '/settings/garments';
  static const garmentEditPattern = '/settings/garments/:key';
  static String garmentEdit(String key) =>
      '/settings/garments/${Uri.encodeComponent(key)}';
  static const garmentNew = '/settings/garments/new';
  static const expenses = '/settings/expenses';
  static const reports = '/settings/reports';

  /// Import customers (and measurements) from a CSV / Excel register.
  static const importRegister = '/settings/import';

  // Guide: stitching lessons and season trends (bundled, offline)
  static const guide = '/guide';
  static const guideLessonPattern = '/guide/lesson/:id';
  static const guideTrendPattern = '/guide/trend/:id';
  static String guideLesson(String id) => '/guide/lesson/$id';
  static String guideTrend(String id) => '/guide/trend/$id';

  // Karigars (workers paid per piece)
  static const workers = '/workers';
  static const workerNew = '/workers/new';
  static const workerPattern = '/workers/:id';
  static const workerEditPattern = '/workers/:id/edit';
  static String worker(String id) => '/workers/$id';
  static String workerEdit(String id) => '/workers/$id/edit';
}
