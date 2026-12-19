import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../domain/catalog/garment_library.dart';
import '../domain/catalog/measurement_fields.dart';
import '../domain/entities/business_profile.dart';
import '../domain/entities/customer.dart';
import '../domain/entities/measurement.dart';
import '../domain/entities/order.dart';
import '../domain/entities/payment.dart';

/// Translated names for every domain enum, in one place.
extension EnumLabelsX on AppLocalizations {
  String status(OrderStatus s) => switch (s) {
    OrderStatus.booked => statusBooked,
    OrderStatus.inProgress => statusInProgress,
    OrderStatus.trial => statusTrial,
    OrderStatus.ready => statusReady,
    OrderStatus.delivered => statusDelivered,
    OrderStatus.cancelled => statusCancelled,
  };

  String stage(ProductionStage s) => switch (s) {
    ProductionStage.received => stageReceived,
    ProductionStage.cutting => stageCutting,
    ProductionStage.stitching => stageStitching,
    ProductionStage.finishing => stageFinishing,
    ProductionStage.trial => stageTrial,
    ProductionStage.ready => stageReady,
    ProductionStage.delivered => stageDelivered,
  };

  String method(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => methodCash,
    PaymentMethod.bankTransfer => methodBankTransfer,
    PaymentMethod.card => methodCard,
    PaymentMethod.mobileWallet => methodMobileWallet,
    PaymentMethod.other => methodOther,
  };

  String paymentKind(PaymentKind k) => switch (k) {
    PaymentKind.advance => paymentKindAdvance,
    PaymentKind.payment => paymentKindPayment,
    PaymentKind.refund => paymentKindRefund,
  };

  String fit(FitPreference f) => switch (f) {
    FitPreference.slim => fitSlim,
    FitPreference.regular => fitRegular,
    FitPreference.loose => fitLoose,
  };

  String gender(Gender g) => switch (g) {
    Gender.unspecified => genderUnspecified,
    Gender.male => genderMale,
    Gender.female => genderFemale,
    Gender.other => genderOther,
  };

  String unit(MeasurementUnit u) => switch (u) {
    MeasurementUnit.inch => unitInch,
    MeasurementUnit.cm => unitCm,
  };

  String fabric(FabricSource s) => switch (s) {
    FabricSource.customer => fabricCustomer,
    FabricSource.shop => fabricShop,
  };

  String expense(ExpenseCategory c) => switch (c) {
    ExpenseCategory.rent => expenseRent,
    ExpenseCategory.electricity => expenseElectricity,
    ExpenseCategory.salaries => expenseSalaries,
    ExpenseCategory.fabric => expenseFabric,
    ExpenseCategory.materials => expenseMaterials,
    ExpenseCategory.transport => expenseTransport,
    ExpenseCategory.machinery => expenseMachinery,
    ExpenseCategory.maintenance => expenseMaintenance,
    ExpenseCategory.packaging => expensePackaging,
    ExpenseCategory.marketing => expenseMarketing,
    ExpenseCategory.other => expenseOther,
  };

  String category(GarmentCategory c) => switch (c) {
    GarmentCategory.pakistani => categoryPakistani,
    GarmentCategory.indian => categoryIndian,
    GarmentCategory.arabic => categoryArabic,
    GarmentCategory.formal => categoryFormal,
    GarmentCategory.westernMen => categoryWesternMen,
    GarmentCategory.westernWomen => categoryWesternWomen,
    GarmentCategory.african => categoryAfrican,
    GarmentCategory.bridal => categoryBridal,
    GarmentCategory.kids => categoryKids,
    GarmentCategory.uniform => categoryUniform,
    GarmentCategory.sportswear => categorySportswear,
    GarmentCategory.alteration => categoryAlteration,
    GarmentCategory.custom => categoryCustom,
  };

  String audience(Audience a) => switch (a) {
    Audience.men => audienceMen,
    Audience.women => audienceWomen,
    Audience.kids => audienceKids,
    Audience.unisex => audienceUnisex,
  };

  String region(BodyRegion r) => switch (r) {
    BodyRegion.neck => regionNeck,
    BodyRegion.torso => regionTorso,
    BodyRegion.arm => regionArm,
    BodyRegion.waist => regionWaist,
    BodyRegion.leg => regionLeg,
    BodyRegion.length => regionLength,
    BodyRegion.other => regionOther,
  };
}

/// Icons that stand for domain values across the app.
abstract final class TailorIcons {
  static IconData category(GarmentCategory c) => switch (c) {
    GarmentCategory.pakistani => Icons.checkroom,
    GarmentCategory.indian => Icons.auto_awesome,
    GarmentCategory.arabic => Icons.mosque_outlined,
    GarmentCategory.formal => Icons.business_center_outlined,
    GarmentCategory.westernMen => Icons.dry_cleaning_outlined,
    GarmentCategory.westernWomen => Icons.woman_outlined,
    GarmentCategory.african => Icons.palette_outlined,
    GarmentCategory.bridal => Icons.favorite_outline,
    GarmentCategory.kids => Icons.child_care,
    GarmentCategory.uniform => Icons.badge_outlined,
    GarmentCategory.sportswear => Icons.sports_soccer,
    GarmentCategory.alteration => Icons.content_cut,
    GarmentCategory.custom => Icons.design_services_outlined,
  };

  static IconData stage(ProductionStage s) => switch (s) {
    ProductionStage.received => Icons.inventory_2_outlined,
    ProductionStage.cutting => Icons.content_cut,
    ProductionStage.stitching => Icons.gesture,
    ProductionStage.finishing => Icons.auto_fix_high,
    ProductionStage.trial => Icons.accessibility_new,
    ProductionStage.ready => Icons.check_circle_outline,
    ProductionStage.delivered => Icons.local_shipping_outlined,
  };

  static IconData method(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => Icons.payments_outlined,
    PaymentMethod.bankTransfer => Icons.account_balance_outlined,
    PaymentMethod.card => Icons.credit_card,
    PaymentMethod.mobileWallet => Icons.phone_android,
    PaymentMethod.other => Icons.more_horiz,
  };

  static IconData expense(ExpenseCategory c) => switch (c) {
    ExpenseCategory.rent => Icons.storefront_outlined,
    ExpenseCategory.electricity => Icons.bolt,
    ExpenseCategory.salaries => Icons.groups_outlined,
    ExpenseCategory.fabric => Icons.texture,
    ExpenseCategory.materials => Icons.radio_button_checked,
    ExpenseCategory.transport => Icons.local_shipping_outlined,
    ExpenseCategory.machinery => Icons.precision_manufacturing_outlined,
    ExpenseCategory.maintenance => Icons.build_outlined,
    ExpenseCategory.packaging => Icons.inventory_2_outlined,
    ExpenseCategory.marketing => Icons.campaign_outlined,
    ExpenseCategory.other => Icons.receipt_long_outlined,
  };
}
