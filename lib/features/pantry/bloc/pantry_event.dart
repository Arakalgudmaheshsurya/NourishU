part of 'pantry_bloc.dart';

sealed class PantryEvent extends Equatable {
  const PantryEvent();

  @override
  List<Object> get props => [];
}

class PantryLoadEvent extends PantryEvent {}

class PantrySearchEvent extends PantryEvent {
  final String query;
  const PantrySearchEvent(this.query);

  @override
  List<Object> get props => [query];
}

class PantrySearchClearEvent extends PantryEvent {}
