import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';
import 'package:nourishu_ai/main.dart';

class PantrySubmissionCubit extends Cubit<PantrySubmissionState> {
  PantrySubmissionCubit() : super(PantrySubmissionIdealState());

  uploadData(PantryModel model) async {
    emit(PantrySubmissionLoadingState());
    try {
      var response = await supabase
          .from("pantry_items")
          .update(model.toJson())
          .eq('id', model!.id);

      emit(PantrySubmissionSuccessState());
    } catch (e) {
      emit(PantrySubmissionErrorState(error: e.toString()));
    }
  }
}

sealed class PantrySubmissionState extends Equatable {
  @override
  List<Object> get props => [];
}

class PantrySubmissionLoadingState extends PantrySubmissionState {}

class PantrySubmissionIdealState extends PantrySubmissionState {}

class PantrySubmissionSuccessState extends PantrySubmissionState {}

class PantrySubmissionErrorState extends PantrySubmissionState {
  final String error;

  PantrySubmissionErrorState({required this.error});

  @override
  List<Object> get props => [error];
}
