part of 'nutrients_intake_cubit.dart';

sealed class NutrientsIntakeState extends Equatable {
  const NutrientsIntakeState();

  @override
  List<Object> get props => [];
}

final class NutrientsIntakeInitial extends NutrientsIntakeState {}

final class NutrientsIntakeLoading extends NutrientsIntakeState {}

final class NutrientsIntakeLoaded extends NutrientsIntakeState {
  final DateTime start;
  final DateTime end;
  final NutrientsAggregate data;

  const NutrientsIntakeLoaded({
    required this.start,
    required this.end,
    required this.data,
  });
}
