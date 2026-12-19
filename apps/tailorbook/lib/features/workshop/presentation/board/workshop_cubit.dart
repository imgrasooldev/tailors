import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/repositories/order_repository.dart';

enum WorkshopStatus { loading, ready, failure }

/// A move the user can take back from the snackbar.
class StageMove extends Equatable {
  const new({required this.card, required this.from, required this.to});

  final ProductionCard card;
  final ProductionStage from;
  final ProductionStage to;

  @override
  List<Object?> get props => [card.item.id, from, to];
}

class WorkshopState extends Equatable {
  const new({
    this.status = WorkshopStatus.loading,
    this.cards = const [],
    this.now,
    this.lastMove,
    this.moveId = 0,
    this.failure,
  });

  final WorkshopStatus status;
  final List<ProductionCard> cards;
  final DateTime? now;

  /// Last move, for the undo snackbar; [moveId] changes on every move.
  final StageMove? lastMove;
  final int moveId;
  final Failure? failure;

  List<ProductionCard> inStage(ProductionStage stage) =>
      cards.where((c) => c.item.stage == stage).toList();

  /// Pieces (by quantity) still in the workshop.
  int get pieces => cards.fold(0, (sum, c) => sum + c.item.quantity);

  bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal();
    final y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  int get dueToday => now == null
      ? 0
      : cards
            .where(
              (c) =>
                  c.item.stage != ProductionStage.ready &&
                  _sameDay(c.dueAt, now!),
            )
            .length;

  int get overdue => now == null
      ? 0
      : cards
            .where(
              (c) =>
                  c.item.stage != ProductionStage.ready &&
                  c.dueAt.isBefore(now!) &&
                  !_sameDay(c.dueAt, now!),
            )
            .length;

  WorkshopState copyWith({
    WorkshopStatus? status,
    List<ProductionCard>? cards,
    DateTime? now,
    StageMove? lastMove,
    int? moveId,
    Failure? failure,
  }) => WorkshopState(
    status: status ?? this.status,
    cards: cards ?? this.cards,
    now: now ?? this.now,
    lastMove: lastMove ?? this.lastMove,
    moveId: moveId ?? this.moveId,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, cards, now, lastMove, moveId, failure];
}

/// The workshop board: every piece not yet delivered, by stage.
class WorkshopCubit extends Cubit<WorkshopState> {
  new(this._orders, this._clock) : super(const WorkshopState());

  final OrderRepository _orders;
  final Clock _clock;
  StreamSubscription<List<ProductionCard>>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _orders.watchProduction().listen(
      (cards) => emit(
        state.copyWith(
          status: WorkshopStatus.ready,
          cards: cards,
          now: _clock.nowUtc(),
        ),
      ),
      onError: (Object error, StackTrace stackTrace) => emit(
        state.copyWith(
          status: WorkshopStatus.failure,
          failure: StorageFailure(cause: error, stackTrace: stackTrace),
        ),
      ),
    );
  }

  /// One step forward (received → cutting → …). No-op at the last stage.
  Future<void> advance(ProductionCard card) async {
    final next = card.item.stage.next;
    if (next != null) await moveTo(card, next);
  }

  Future<void> moveTo(ProductionCard card, ProductionStage stage) async {
    final from = card.item.stage;
    if (from == stage) return;
    final result = await _orders.setItemStage(card.item.id, stage);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
      return;
    }
    emit(
      state.copyWith(
        lastMove: StageMove(card: card, from: from, to: stage),
        moveId: state.moveId + 1,
      ),
    );
  }

  /// Puts the last moved piece back where it was.
  Future<void> undo(StageMove move) async {
    final result = await _orders.setItemStage(move.card.item.id, move.from);
    if (result case Err(:final failure)) emit(state.copyWith(failure: failure));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
