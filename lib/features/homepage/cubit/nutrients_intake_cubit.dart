import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:nourishu_ai/features/homepage/models/nutrients_display_model.dart';
import 'package:nourishu_ai/main.dart';

part 'nutrients_intake_state.dart';

class NutrientsIntakeCubit extends Cubit<NutrientsIntakeState> {
  NutrientsIntakeCubit() : super(NutrientsIntakeInitial());

  loadNutrients() async {
    emit(NutrientsIntakeLoading());
    try {
      // 1. Get the current time in the local timezone.
      final now = DateTime.now();

      // 2. Calculate the start of today (midnight).
      final startOfToday = DateTime(now.year, now.month, now.day);

      // 3. Calculate the start of tomorrow (the exclusive end of our range).
      final tomorrow = startOfToday.add(const Duration(days: 1));

      final startOfTomorrow = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
      );
      // 4. Perform the query.
      // We are looking for timestamps where:
      // created_at >= start of today AND created_at < start of tomorrow
      final data = await supabase
          .from('nutrients_intake') // <-- Replace with your table name
          .select()
          .gte('created_at', startOfToday.toIso8601String())
          .lt('created_at', startOfTomorrow.toIso8601String())
          .eq("user_id", supabase.auth.currentUser!.id);

      emit(
        NutrientsIntakeLoaded(
          start: startOfToday,
          end: startOfTomorrow,
          data: nutrientsAggregateFromJson(json.encode(data)),
        ),
      );
    } catch (error) {
      print('🚨 Error fetching today\'s data: $error');
      return [];
    }
  }
}
