import 'package:nourishu_ai/features/nutritional_intake/models/nutritional_intake_model.dart';

abstract class IntakeState {}

class IntakeLoading extends IntakeState {}

class IntakeError extends IntakeState {
  final String message;
  IntakeError(this.message);
}

class IntakeLoaded extends IntakeState {
  final List<NutrientIntakeRow> items;
  final List<DailyPoint> days; // aggregated per day
  final DateTime fromUtc;
  final DateTime toUtc;
  IntakeLoaded({
    required this.items,
    required this.days,
    required this.fromUtc,
    required this.toUtc,
  });
}
