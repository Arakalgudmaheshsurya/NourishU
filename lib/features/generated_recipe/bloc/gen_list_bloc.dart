import 'package:bloc/bloc.dart';
import 'package:nourishu_ai/features/generated_recipe/generated_recipe_repo.dart';
import 'package:nourishu_ai/features/generated_recipe/models/saved_generation_model.dart';

part 'gen_list_event.dart';
part 'gen_list_state.dart';

class GenListBloc extends Bloc<GenListEvent, GenListState> {
  GenListBloc(this.repo) : super(const GenListInitial()) {
    on<GenListStarted>(_onStarted);
    on<GenListRefreshed>(_onRefreshed);
    on<GenListLoadMore>(_onLoadMore);
    on<GenListOpenRequested>(_onOpenRequested);
  }

  final GenerationsRepo repo;

  static const _pageSize = 20;

  Future<void> _onStarted(
    GenListStarted event,
    Emitter<GenListState> emit,
  ) async {
    emit(const GenListLoading());
    try {
      final page = await repo.listGenerations(limit: _pageSize);
      emit(GenListLoaded(items: page, hasMore: page.length == _pageSize));
    } catch (e) {
      emit(GenListFailure('Failed to load history. $e'));
    }
  }

  Future<void> _onRefreshed(
    GenListRefreshed event,
    Emitter<GenListState> emit,
  ) async {
    try {
      final page = await repo.listGenerations(limit: _pageSize);
      emit(GenListLoaded(items: page, hasMore: page.length == _pageSize));
    } catch (e) {
      emit(GenListFailure('Failed to refresh. $e'));
    }
  }

  Future<void> _onLoadMore(
    GenListLoadMore event,
    Emitter<GenListState> emit,
  ) async {
    final s = state;
    if (s is! GenListLoaded || s.loadingMore || !s.hasMore) return;
    emit(s.copyWith(loadingMore: true));
    try {
      final cursor = s.items.isEmpty ? null : s.items.last.createdAt;
      final page = await repo.listGenerations(
        limit: _pageSize,
        beforeCreatedAt: cursor,
      );
      final merged = [...s.items, ...page];
      emit(GenListLoaded(items: merged, hasMore: page.length == _pageSize));
    } catch (e) {
      emit(GenListFailure('Failed to load more. $e'));
    }
  }

  Future<void> _onOpenRequested(
    GenListOpenRequested event,
    Emitter<GenListState> emit,
  ) async {
    final prevItems = (state is GenListLoaded)
        ? (state as GenListLoaded).items
        : <GenerationListItem>[];
    try {
      final detail = await repo.loadGenerationDetail(event.generationId);
      emit(GenListOpenSuccess(detail.recipeRows, prevItems));
      // After emitting one-off state, return to the loaded view to keep list visible
      emit(GenListLoaded(items: prevItems, hasMore: true));
    } catch (e) {
      emit(GenListFailure('Failed to open generation. $e'));
    }
  }
}
