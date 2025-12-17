part of 'gen_list_bloc.dart';

sealed class GenListEvent {
  const GenListEvent();
}

class GenListStarted extends GenListEvent {
  const GenListStarted();
}

class GenListRefreshed extends GenListEvent {
  const GenListRefreshed();
}

class GenListLoadMore extends GenListEvent {
  const GenListLoadMore();
}

class GenListOpenRequested extends GenListEvent {
  final String generationId;
  const GenListOpenRequested(this.generationId);
}
