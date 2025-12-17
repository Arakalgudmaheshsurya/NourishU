import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/onboarding/model/onboarding_model.dart';

class OnboardingDataCubit extends Cubit<OnboardingModel> {
  OnboardingDataCubit() : super(OnboardingModel());

  updateData(OnboardingModel model) {
    emit(model);
  }

  updatePreferences(String preference) {
    List<String> preferences = List.from(state.dietPreferences);
    if (preferences.contains(preference)) {
      preferences.remove(preference);
    } else {
      preferences.add(preference);
    }

    emit(state.copyWith(dietPreferences: preferences));
  }

  updateAllergies(String allergy) {
    List<String> allergies = List.from(state.allergies);
    if (allergies.contains(allergy)) {
      allergies.remove(allergy);
    } else {
      allergies.add(allergy);
    }

    emit(state.copyWith(allergies: allergies));
  }
}
