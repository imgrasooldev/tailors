import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/business_profile.dart';
import '../../domain/entities/garment_settings.dart';
import '../format/measure_format.dart';
import '../format/money_format.dart';
import 'shop_cubit.dart';

/// `context.shop.money(1500)`, `context.shop.measure(38.5)`…
///
/// Reading through [watch] rebuilds the widget when the profile changes
/// (e.g. the user switches inches → cm).
extension ShopContextX on BuildContext {
  ShopView get shop => ShopView(watch<ShopCubit>().state, this);

  /// For callbacks, where `watch` is not allowed.
  ShopView get shopNow => ShopView(read<ShopCubit>().state, this);
}

class ShopView {
  const new(this.state, this._context);

  final ShopState state;
  final BuildContext _context;

  BusinessProfile get profile => state.profile;
  GarmentCatalog get catalog => state.catalog;
  MeasurementUnit get unit => profile.unit;
  String get language => Localizations.localeOf(_context).languageCode;

  MoneyFormat get moneyFormat => MoneyFormat(
    symbol: profile.currencySymbol,
    decimals: profile.currencyDecimals,
    locale: Localizations.localeOf(_context).toLanguageTag(),
  );

  /// Minor units → "Rs 1,500".
  String money(int minor) => moneyFormat.format(minor);

  /// Inches → "38½" or "97.8" depending on the shop's unit.
  String measure(double inches) => MeasureFormat(unit).format(inches);

  String date(DateTime utc) =>
      DateFormat.yMMMd(language).format(utc.toLocal());

  String shortDate(DateTime utc) =>
      DateFormat.MMMd(language).format(utc.toLocal());

  String weekdayDate(DateTime utc) =>
      DateFormat.MMMEd(language).format(utc.toLocal());

  String time(DateTime utc) => DateFormat.jm(language).format(utc.toLocal());
}
