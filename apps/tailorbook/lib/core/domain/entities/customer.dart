import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

enum Gender { unspecified, male, female, other }

/// A person the shop sews for. Family members are customers too, linked to
/// the head of the family through [familyHeadId].
class Customer extends Equatable {
  const new({
    required this.id,
    required this.number,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.phone = '',
    this.whatsapp = '',
    this.email = '',
    this.gender = Gender.unspecified,
    this.address = '',
    this.notes = '',
    this.isVip = false,
    this.birthday,
    this.familyHeadId,
    this.relation = '',
  });

  final String id;

  /// Shop-facing id, shown as `C-0007`.
  final int number;
  final String name;
  final String phone;
  final String whatsapp;
  final String email;
  final Gender gender;
  final String address;
  final String notes;
  final bool isVip;
  final DateTime? birthday;

  /// Set for family members ("son of …"); null for the main customer.
  final String? familyHeadId;
  final String relation;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get code => 'C-${number.toString().padLeft(4, '0')}';

  /// Number used for WhatsApp and calls: WhatsApp first, then phone.
  String get contactNumber => whatsapp.isNotEmpty ? whatsapp : phone;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p.characters.first).join().toUpperCase();
  }

  @override
  List<Object?> get props => [
    id,
    number,
    name,
    phone,
    whatsapp,
    email,
    gender,
    address,
    notes,
    isVip,
    birthday,
    familyHeadId,
    relation,
    createdAt,
    updatedAt,
  ];
}

extension on String {
  /// First user-perceived character, safe for Urdu and emoji.
  Iterable<String> get characters => runes.map(String.fromCharCode);
}

/// What the user typed in the customer form.
class CustomerDraft extends Equatable {
  const new({
    required this.name,
    this.id,
    this.phone = '',
    this.whatsapp = '',
    this.email = '',
    this.gender = Gender.unspecified,
    this.address = '',
    this.notes = '',
    this.isVip = false,
    this.birthday,
    this.familyHeadId,
    this.relation = '',
  });

  factory fromCustomer(Customer c) => CustomerDraft(
    id: c.id,
    name: c.name,
    phone: c.phone,
    whatsapp: c.whatsapp,
    email: c.email,
    gender: c.gender,
    address: c.address,
    notes: c.notes,
    isVip: c.isVip,
    birthday: c.birthday,
    familyHeadId: c.familyHeadId,
    relation: c.relation,
  );

  static const nameRequired = 'name_required';
  static const phoneInvalid = 'phone_invalid';
  static const emailInvalid = 'email_invalid';

  final String? id;
  final String name;
  final String phone;
  final String whatsapp;
  final String email;
  final Gender gender;
  final String address;
  final String notes;
  final bool isVip;
  final DateTime? birthday;
  final String? familyHeadId;
  final String relation;

  bool get isNew => id == null;

  static final _phone = RegExp(r'^\+?[0-9 ()\-]{6,20}$');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  ValidationFailure? validate() {
    final errors = <String, String>{
      if (name.trim().isEmpty) 'name': nameRequired,
      if (phone.trim().isNotEmpty && !_phone.hasMatch(phone.trim()))
        'phone': phoneInvalid,
      if (whatsapp.trim().isNotEmpty && !_phone.hasMatch(whatsapp.trim()))
        'whatsapp': phoneInvalid,
      if (email.trim().isNotEmpty && !_email.hasMatch(email.trim()))
        'email': emailInvalid,
    };
    return errors.isEmpty ? null : ValidationFailure(fieldErrors: errors);
  }

  CustomerDraft copyWith({
    String? name,
    String? phone,
    String? whatsapp,
    String? email,
    Gender? gender,
    String? address,
    String? notes,
    bool? isVip,
    DateTime? birthday,
    bool clearBirthday = false,
    String? familyHeadId,
    String? relation,
  }) => CustomerDraft(
    id: id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    whatsapp: whatsapp ?? this.whatsapp,
    email: email ?? this.email,
    gender: gender ?? this.gender,
    address: address ?? this.address,
    notes: notes ?? this.notes,
    isVip: isVip ?? this.isVip,
    birthday: clearBirthday ? null : birthday ?? this.birthday,
    familyHeadId: familyHeadId ?? this.familyHeadId,
    relation: relation ?? this.relation,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    whatsapp,
    email,
    gender,
    address,
    notes,
    isVip,
    birthday,
    familyHeadId,
    relation,
  ];
}
