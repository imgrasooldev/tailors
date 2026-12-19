import 'package:kit_core/kit_core.dart';

import '../entities/customer.dart';

abstract interface class CustomerRepository {
  /// Customers, most recently updated first. [query] matches name, phone
  /// or code (`C-0012` or just `12`).
  Stream<List<Customer>> watchCustomers({String query = ''});

  Stream<Customer?> watchCustomer(String id);

  /// The family members linked to [headId].
  Stream<List<Customer>> watchFamily(String headId);

  Future<Result<Customer>> getCustomer(String id);

  /// Creates (assigning the next customer number) or updates.
  Future<Result<Customer>> saveCustomer(CustomerDraft draft);

  /// Soft delete. Their orders and measurements stay for the books.
  Future<Result<void>> deleteCustomer(String id);

  /// Customers whose phone matches [phone] (digits only), for duplicate
  /// warnings. Excludes [exceptId].
  Future<Result<List<Customer>>> findByPhone(String phone, {String? exceptId});
}
