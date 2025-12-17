import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/main.dart';

class LikeCubit extends Cubit<bool?> {
  LikeCubit() : super(false);

  void toggleLike(String recipeId) async {
    emit(null);
    String uid = supabase.auth.currentUser!.id;
    // If already in the database remove it else add it
    try {
      var response = await supabase
          .from('likes')
          .select("*")
          .eq("user_id", uid)
          .eq("recipe_id", recipeId);

      if (response.isEmpty) {
        await supabase.from("likes").insert({
          "user_id": uid,
          "recipe_id": recipeId,
        });
      } else {
        await supabase
            .from("likes")
            .delete()
            .eq("user_id", uid)
            .eq("recipe_id", recipeId);
      }

      loadInitial(recipeId);
    } catch (e) {
      emit(false);
    }
  }

  loadInitial(String recipeId) async {
    emit(null);
    String uid = supabase.auth.currentUser!.id;
    var response = await supabase
        .from('likes')
        .select("*")
        .eq("user_id", uid)
        .eq("recipe_id", recipeId);
    if (response.isEmpty) {
      emit(false);
    } else {
      emit(true);
    }
  }
}
