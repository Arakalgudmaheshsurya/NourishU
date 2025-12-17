import 'dart:convert';
import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_cubits/user_session_cubit.dart';
import 'package:nourishu_ai/core_models/user_session_model.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';
import 'package:nourishu_ai/main.dart';

part 'pantry_event.dart';
part 'pantry_state.dart';

class PantryBloc extends Bloc<PantryEvent, PantryState> {
  final BuildContext context;
  PantryBloc({required this.context}) : super(PantryInitial()) {
    on<PantryLoadEvent>((event, emit) async {
      emit(PantryLoading());
      try {
        UserSessionModel? userSessionModel = context
            .read<UserSessionCubit>()
            .state;

        if (userSessionModel != null) {
          var response = await supabase
              .from("pantry_items")
              .select()
              .eq("university", userSessionModel.university);
          if (response.isEmpty) {
            emit(PantryEmpty());
          } else {
            List<PantryModel> pantryItems = pantryModelFromJson(
              jsonEncode(response),
            );
            emit(
              PantryLoaded(allItems: pantryItems, displayItems: pantryItems),
            );
          }
        } else {
          emit(PantryEmpty());
        }
      } catch (e) {
        log(e.toString());
        emit(PantryError());
      }
    });

    on<PantrySearchEvent>((event, emit) {
      if (state is PantryLoaded) {
        final pantryState = state as PantryLoaded;
        final filteredItems = pantryState.allItems.where((item) {
          return item.name.toLowerCase().contains(event.query.toLowerCase());
        }).toList();
        emit(
          PantryLoaded(
            allItems: pantryState.allItems,
            displayItems: filteredItems,
          ),
        );
      }
    });

    on<PantrySearchClearEvent>((event, emit) {
      if (state is PantryLoaded) {
        final pantryState = state as PantryLoaded;
        emit(
          PantryLoaded(
            allItems: pantryState.allItems,
            displayItems: pantryState.allItems,
          ),
        );
      }
    });
  }
}
