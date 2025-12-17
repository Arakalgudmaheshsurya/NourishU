part of 'gen_list_bloc.dart';

sealed class GenListState {
  const GenListState();
}

class GenListInitial extends GenListState {
  const GenListInitial();
}

class GenListLoading extends GenListState {
  const GenListLoading();
}

class GenListLoaded extends GenListState {
  final List<GenerationListItem> items;
  final bool hasMore;
  final bool loadingMore;
  const GenListLoaded({
    required this.items,
    required this.hasMore,
    this.loadingMore = false,
  });

  GenListLoaded copyWith({
    List<GenerationListItem>? items,
    bool? hasMore,
    bool? loadingMore,
  }) => GenListLoaded(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

class GenListFailure extends GenListState {
  final String message;
  const GenListFailure(this.message);
}

// One-off side-effect state when opening a generation
class GenListOpenSuccess extends GenListState {
  final List<Map<String, dynamic>> recipeRows; // raw DB rows
  final List<GenerationListItem>
  items; // keep current list to render while navigating
  const GenListOpenSuccess(this.recipeRows, this.items);
}
