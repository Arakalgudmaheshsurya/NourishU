part of 'pantry_bloc.dart';

sealed class PantryState extends Equatable {
  const PantryState();

  @override
  List<Object> get props => [];
}

final class PantryInitial extends PantryState {}

final class PantryLoading extends PantryState {}

final class PantryLoaded extends PantryState {
  final List<PantryModel> allItems;
  final List<PantryModel> displayItems;

  const PantryLoaded({required this.allItems, required this.displayItems});

  @override
  List<Object> get props => [allItems, displayItems];
}

final class PantryEmpty extends PantryState {}

final class PantryError extends PantryState {}
