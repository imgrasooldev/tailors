import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

/// A karigar: stitches pieces and is paid per piece.
class Worker extends Equatable {
  const new({
    required this.id,
    required this.name,
    this.phone = '',
    this.skill = '',
    this.rates = const {},
    this.isActive = true,
    this.notes = '',
  });

  final String id;
  final String name;
  final String phone;

  /// Free text, e.g. "Shalwar kameez, waistcoat".
  final String skill;

  /// Garment key → default rate per piece (minor units).
  final Map<String, int> rates;
  final bool isActive;
  final String notes;

  int rateFor(String garmentKey) => rates[garmentKey] ?? 0;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => String.fromCharCode(p.runes.first).toUpperCase())
        .join();
  }

  @override
  List<Object?> get props => [id, name, phone, skill, rates, isActive, notes];
}

class WorkerDraft extends Equatable {
  const new({
    required this.name,
    this.id,
    this.phone = '',
    this.skill = '',
    this.rates = const {},
    this.isActive = true,
    this.notes = '',
  });

  factory fromWorker(Worker w) => WorkerDraft(
    id: w.id,
    name: w.name,
    phone: w.phone,
    skill: w.skill,
    rates: w.rates,
    isActive: w.isActive,
    notes: w.notes,
  );

  static const nameRequired = 'name_required';
  static const rateInvalid = 'rate_invalid';

  final String? id;
  final String name;
  final String phone;
  final String skill;
  final Map<String, int> rates;
  final bool isActive;
  final String notes;

  bool get isNew => id == null;

  ValidationFailure? validate() {
    final errors = <String, String>{
      if (name.trim().isEmpty) 'name': nameRequired,
      if (rates.values.any((r) => r < 0)) 'rates': rateInvalid,
    };
    return errors.isEmpty ? null : ValidationFailure(fieldErrors: errors);
  }

  WorkerDraft copyWith({
    String? name,
    String? phone,
    String? skill,
    Map<String, int>? rates,
    bool? isActive,
    String? notes,
  }) => WorkerDraft(
    id: id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    skill: skill ?? this.skill,
    rates: rates ?? this.rates,
    isActive: isActive ?? this.isActive,
    notes: notes ?? this.notes,
  );

  @override
  List<Object?> get props => [id, name, phone, skill, rates, isActive, notes];
}

/// Money between shop and karigar. Earnings are not entries: they come
/// from stitched pieces ([WorkerJob]).
enum WorkerEntryKind {
  /// Paid before the work is settled; reduces what the shop owes.
  advance,

  /// Settlement paid out; reduces what the shop owes.
  payout,

  /// Extra on top of piece rates; increases what the shop owes.
  bonus,

  /// Fine or damage cut; reduces what the shop owes.
  deduction;

  /// Effect on the shop's balance owed to the karigar.
  int signed(int amount) => switch (this) {
    bonus => amount,
    advance || payout || deduction => -amount,
  };
}

class WorkerEntry extends Equatable {
  const new({
    required this.id,
    required this.workerId,
    required this.kind,
    required this.amount,
    required this.at,
    this.note = '',
  });

  final String id;
  final String workerId;
  final WorkerEntryKind kind;
  final int amount;
  final DateTime at;
  final String note;

  @override
  List<Object?> get props => [id, workerId, kind, amount, at, note];
}

class WorkerEntryDraft extends Equatable {
  const new({
    required this.workerId,
    required this.kind,
    required this.amount,
    required this.at,
    this.note = '',
  });

  static const amountRequired = 'amount_required';

  final String workerId;
  final WorkerEntryKind kind;
  final int amount;
  final DateTime at;
  final String note;

  ValidationFailure? validate() => amount <= 0
      ? const ValidationFailure(fieldErrors: {'amount': amountRequired})
      : null;

  @override
  List<Object?> get props => [workerId, kind, amount, at, note];
}

/// One assigned piece, as the karigar's work sheet shows it.
class WorkerJob extends Equatable {
  const new({
    required this.itemId,
    required this.orderId,
    required this.orderNumber,
    required this.customerName,
    required this.garmentKey,
    required this.garmentName,
    required this.quantity,
    required this.rate,
    required this.dueAt,
    required this.isStitched,
    this.stitchedAt,
  });

  final String itemId;
  final String orderId;
  final String orderNumber;
  final String customerName;
  final String garmentKey;
  final String garmentName;
  final int quantity;

  /// Per piece, minor units.
  final int rate;
  final DateTime dueAt;
  final bool isStitched;
  final DateTime? stitchedAt;

  int get amount => rate * quantity;

  @override
  List<Object?> get props => [
    itemId,
    orderId,
    orderNumber,
    customerName,
    garmentKey,
    garmentName,
    quantity,
    rate,
    dueAt,
    isStitched,
    stitchedAt,
  ];
}

/// A karigar with their running account.
class WorkerAccount extends Equatable {
  const new({
    required this.worker,
    this.earned = 0,
    this.entriesTotal = 0,
    this.piecesInHand = 0,
    this.piecesDone = 0,
  });

  final Worker worker;

  /// Rate × quantity of every stitched piece.
  final int earned;

  /// Sum of entries with their sign (bonus +, others −).
  final int entriesTotal;

  /// Assigned pieces not yet stitched.
  final int piecesInHand;

  /// Stitched pieces.
  final int piecesDone;

  /// What the shop owes the karigar now (negative = karigar owes the shop,
  /// e.g. after a big advance).
  int get balance => earned + entriesTotal;

  @override
  List<Object?> get props => [
    worker,
    earned,
    entriesTotal,
    piecesInHand,
    piecesDone,
  ];
}
