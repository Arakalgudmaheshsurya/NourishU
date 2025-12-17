import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';

class PantryItemSelectionCubit extends Cubit<List<PantryModel>> {
  PantryItemSelectionCubit() : super([]);

  updateItem(PantryModel model) {
    List<PantryModel> items = state;

    if (items.contains(model)) {
      items.remove(model);
    } else {
      items.add(model);
    }
    emit(List.from(items));
  }

  clearSelection() {
    emit([]);
  }
}
