import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:nourishu_ai/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'signup_event.dart';
part 'signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  SignupBloc() : super(SignupInitial()) {
    on<SignupEvent>((event, emit) {});

    on<SignupSubmitted>((event, emit) async {
      emit(SignupLoading());
      try {
        log("Before sending the request");
        AuthResponse response = await supabase.auth.signUp(
          password: event.password,
          email: event.email,
          data: {"fullname": event.fullName},
        );

        emit(SignupSuccess());
      } on AuthApiException catch (e) {
        emit(SignupFailure(e.message));
        return;
      } catch (e) {
        emit(SignupFailure(e.toString()));
      }
    });
  }
}
