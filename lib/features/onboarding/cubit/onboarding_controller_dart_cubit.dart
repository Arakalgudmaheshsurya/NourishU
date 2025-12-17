import 'package:bloc/bloc.dart';

class OnboardingControllerCubit extends Cubit<int> {
  OnboardingControllerCubit() : super(0);

  nextPage() {
    if (state < 3) emit(state + 1);
  }

  previousPage() {
    if (state > 0) {
      emit(state - 1);
    }
  }
}
