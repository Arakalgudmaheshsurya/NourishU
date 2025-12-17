import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_event.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_state.dart';
import 'package:nourishu_ai/features/nutritional_intake/models/nutritional_intake_model.dart';
import 'package:nourishu_ai/features/nutritional_intake/repository/nutritional_repo.dart';

class NutrientsIntakeBloc extends Bloc<IntakeEvent, IntakeState> {
  final NutrientsIntakeRepository repo;
  NutrientsIntakeBloc(this.repo) : super(IntakeLoading()) {
    on<LoadLastWeek>(_onLastWeek);
    on<LoadToday>(_onToday);
    on<LoadRange>(_onRange);
  }

  Future<void> _onLastWeek(LoadLastWeek e, Emitter<IntakeState> emit) async {
    emit(IntakeLoading());
    final now = DateTime.now().toUtc();
    final from = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 6));
    final to = DateTime.utc(now.year, now.month, now.day, 23, 59, 59);
    await _fetchAndEmit(e.userId, from, to, emit);
  }

  Future<void> _onToday(LoadToday e, Emitter<IntakeState> emit) async {
    emit(IntakeLoading());
    final nowLocal = DateTime.now();
    final from = DateTime.utc(nowLocal.year, nowLocal.month, nowLocal.day);
    final to = DateTime.utc(
      nowLocal.year,
      nowLocal.month,
      nowLocal.day,
      23,
      59,
      59,
    );
    await _fetchAndEmit(e.userId, from, to, emit);
  }

  Future<void> _onRange(LoadRange e, Emitter<IntakeState> emit) async {
    emit(IntakeLoading());
    await _fetchAndEmit(e.userId, e.fromUtc, e.toUtc, emit);
  }

  Future<void> _fetchAndEmit(
    String userId,
    DateTime from,
    DateTime to,
    Emitter<IntakeState> emit,
  ) async {
    try {
      final rows = await repo.fetchRange(
        userId: userId,
        fromUtc: from,
        toUtc: to,
      );
      final days = aggregateDaily(rows, from, to);
      emit(IntakeLoaded(items: rows, days: days, fromUtc: from, toUtc: to));
    } catch (e) {
      emit(IntakeError(e.toString()));
    }
  }
}

List<DailyPoint> aggregateDaily(
  List<NutrientIntakeRow> rows,
  DateTime fromUtc,
  DateTime toUtc,
) {
  DateTime d0(DateTime local) => DateTime(local.year, local.month, local.day);
  final map = <DateTime, DailyPoint>{};
  for (final r in rows) {
    final local = r.createdAt.toLocal();
    final k = d0(local);
    final prev = map[k];
    map[k] = DailyPoint(
      day: k,
      calories: (prev?.calories ?? 0) + r.calories,
      protein: (prev?.protein ?? 0) + r.protein,
      carbs: (prev?.carbs ?? 0) + r.carbs,
      fat: (prev?.fat ?? 0) + r.fat,
    );
  }
  final list = <DailyPoint>[];
  for (
    var d = d0(fromUtc.toLocal());
    !d.isAfter(d0(toUtc.toLocal()));
    d = d.add(const Duration(days: 1))
  ) {
    list.add(
      map[d] ?? DailyPoint(day: d, calories: 0, protein: 0, carbs: 0, fat: 0),
    );
  }
  return list;
}
