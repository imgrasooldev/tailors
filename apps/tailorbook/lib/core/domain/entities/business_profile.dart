import 'package:equatable/equatable.dart';

/// Unit measurements are shown and typed in. Values are always stored in
/// inches, so switching the unit never changes saved data.
enum MeasurementUnit {
  inch,
  cm;

  static const cmPerInch = 2.54;

  double fromInches(double inches) =>
      this == inch ? inches : inches * cmPerInch;
  double toInches(double value) => this == inch ? value : value / cmPerInch;
}

/// The shop: name, contact details and the defaults every new order uses.
/// There is one profile per device database.
class BusinessProfile extends Equatable {
  const new({
    required this.name,
    this.ownerName = '',
    this.phone = '',
    this.whatsapp = '',
    this.address = '',
    this.countryCode = 'PK',
    this.currencyCode = 'PKR',
    this.currencySymbol = 'Rs',
    this.currencyDecimals = 0,
    this.unit = MeasurementUnit.inch,
    this.taxPercent = 0,
    this.orderPrefix = 'ORD-',
    this.nextOrderNumber = 1001,
    this.nextCustomerNumber = 1,
    this.defaultDeliveryDays = 7,
    this.invoiceTerms = '',
    this.reminderHour = 10,
    this.expressPercent = 0,
  });

  final String name;
  final String ownerName;
  final String phone;
  final String whatsapp;
  final String address;

  /// ISO 3166 code, e.g. `PK`, `AE`, `US`.
  final String countryCode;

  /// ISO 4217 code and how it is written, e.g. `PKR` / `Rs` / 0 decimals.
  final String currencyCode;
  final String currencySymbol;
  final int currencyDecimals;

  final MeasurementUnit unit;
  final double taxPercent;

  /// Order numbers look like `ORD-1001`.
  final String orderPrefix;
  final int nextOrderNumber;
  final int nextCustomerNumber;

  /// New orders are due this many days after booking.
  final int defaultDeliveryDays;

  /// Printed at the bottom of every invoice.
  final String invoiceTerms;

  /// Local hour delivery reminders fire on the day before delivery.
  final int reminderHour;

  /// Express orders add this percentage of the subtotal as a surcharge.
  final int expressPercent;

  BusinessProfile copyWith({
    String? name,
    String? ownerName,
    String? phone,
    String? whatsapp,
    String? address,
    String? countryCode,
    String? currencyCode,
    String? currencySymbol,
    int? currencyDecimals,
    MeasurementUnit? unit,
    double? taxPercent,
    String? orderPrefix,
    int? nextOrderNumber,
    int? nextCustomerNumber,
    int? defaultDeliveryDays,
    String? invoiceTerms,
    int? reminderHour,
    int? expressPercent,
  }) => BusinessProfile(
    name: name ?? this.name,
    ownerName: ownerName ?? this.ownerName,
    phone: phone ?? this.phone,
    whatsapp: whatsapp ?? this.whatsapp,
    address: address ?? this.address,
    countryCode: countryCode ?? this.countryCode,
    currencyCode: currencyCode ?? this.currencyCode,
    currencySymbol: currencySymbol ?? this.currencySymbol,
    currencyDecimals: currencyDecimals ?? this.currencyDecimals,
    unit: unit ?? this.unit,
    taxPercent: taxPercent ?? this.taxPercent,
    orderPrefix: orderPrefix ?? this.orderPrefix,
    nextOrderNumber: nextOrderNumber ?? this.nextOrderNumber,
    nextCustomerNumber: nextCustomerNumber ?? this.nextCustomerNumber,
    defaultDeliveryDays: defaultDeliveryDays ?? this.defaultDeliveryDays,
    invoiceTerms: invoiceTerms ?? this.invoiceTerms,
    reminderHour: reminderHour ?? this.reminderHour,
    expressPercent: expressPercent ?? this.expressPercent,
  );

  @override
  List<Object?> get props => [
    name,
    ownerName,
    phone,
    whatsapp,
    address,
    countryCode,
    currencyCode,
    currencySymbol,
    currencyDecimals,
    unit,
    taxPercent,
    orderPrefix,
    nextOrderNumber,
    nextCustomerNumber,
    defaultDeliveryDays,
    invoiceTerms,
    reminderHour,
    expressPercent,
  ];
}

/// A country preset for the setup screen: currency and unit in one tap.
class CountryPreset extends Equatable {
  const new(
    this.code,
    this.name,
    this.currencyCode,
    this.currencySymbol, {
    this.decimals = 2,
    this.unit = MeasurementUnit.inch,
    this.dialCode = '',
  });

  final String code;
  final String name;
  final String currencyCode;
  final String currencySymbol;
  final int decimals;
  final MeasurementUnit unit;
  final String dialCode;

  static const all = [
    CountryPreset('PK', 'Pakistan', 'PKR', 'Rs', decimals: 0, dialCode: '92'),
    CountryPreset('IN', 'India', 'INR', '₹', decimals: 0, dialCode: '91'),
    CountryPreset('BD', 'Bangladesh', 'BDT', '৳', decimals: 0, dialCode: '880'),
    CountryPreset(
      'AE',
      'United Arab Emirates',
      'AED',
      'AED',
      unit: MeasurementUnit.cm,
      dialCode: '971',
    ),
    CountryPreset(
      'SA',
      'Saudi Arabia',
      'SAR',
      'SAR',
      unit: MeasurementUnit.cm,
      dialCode: '966',
    ),
    CountryPreset(
      'QA',
      'Qatar',
      'QAR',
      'QAR',
      unit: MeasurementUnit.cm,
      dialCode: '974',
    ),
    CountryPreset(
      'KW',
      'Kuwait',
      'KWD',
      'KD',
      decimals: 3,
      unit: MeasurementUnit.cm,
      dialCode: '965',
    ),
    CountryPreset(
      'OM',
      'Oman',
      'OMR',
      'OMR',
      decimals: 3,
      unit: MeasurementUnit.cm,
      dialCode: '968',
    ),
    CountryPreset(
      'BH',
      'Bahrain',
      'BHD',
      'BD',
      decimals: 3,
      unit: MeasurementUnit.cm,
      dialCode: '973',
    ),
    CountryPreset(
      'EG',
      'Egypt',
      'EGP',
      'E£',
      unit: MeasurementUnit.cm,
      dialCode: '20',
    ),
    CountryPreset(
      'TR',
      'Türkiye',
      'TRY',
      '₺',
      unit: MeasurementUnit.cm,
      dialCode: '90',
    ),
    CountryPreset('NG', 'Nigeria', 'NGN', '₦', decimals: 0, dialCode: '234'),
    CountryPreset(
      'KE',
      'Kenya',
      'KES',
      'KSh',
      decimals: 0,
      unit: MeasurementUnit.cm,
      dialCode: '254',
    ),
    CountryPreset(
      'GH',
      'Ghana',
      'GHS',
      'GH₵',
      unit: MeasurementUnit.cm,
      dialCode: '233',
    ),
    CountryPreset(
      'ZA',
      'South Africa',
      'ZAR',
      'R',
      unit: MeasurementUnit.cm,
      dialCode: '27',
    ),
    CountryPreset(
      'ID',
      'Indonesia',
      'IDR',
      'Rp',
      decimals: 0,
      unit: MeasurementUnit.cm,
      dialCode: '62',
    ),
    CountryPreset(
      'MY',
      'Malaysia',
      'MYR',
      'RM',
      unit: MeasurementUnit.cm,
      dialCode: '60',
    ),
    CountryPreset('GB', 'United Kingdom', 'GBP', '£', dialCode: '44'),
    CountryPreset('EU', 'Eurozone', 'EUR', '€', unit: MeasurementUnit.cm),
    CountryPreset('US', 'United States', 'USD', r'$', dialCode: '1'),
    CountryPreset('CA', 'Canada', 'CAD', r'$', dialCode: '1'),
    CountryPreset(
      'AU',
      'Australia',
      'AUD',
      r'$',
      unit: MeasurementUnit.cm,
      dialCode: '61',
    ),
  ];

  static CountryPreset? byCode(String code) =>
      all.where((c) => c.code == code).firstOrNull;

  @override
  List<Object?> get props => [code, currencyCode];
}
