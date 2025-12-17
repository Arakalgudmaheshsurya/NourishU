import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:nourishu_ai/features/onboarding/presentation/onboarding_main.dart';
import 'package:nourishu_ai/features/splash/splash_view.dart';
import 'package:nourishu_ai/utils/local_storage.dart';
import 'package:nourishu_ai/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginWithEmailEvent>((event, emit) async {
      emit(LoginLoading());
      try {
        var response = await supabase.auth.signInWithPassword(
          email: event.email,
          password: event.password,
        );
        if (response.session != null && response.user != null) {
          String accessToken = response.session!.accessToken;
          String refreshToken = response.session!.refreshToken ?? "";
          await LocalAppStorage().saveTokens(accessToken, refreshToken);

          var userData = await supabase
              .from("users")
              .select()
              .eq("user_id", response.user!.id);

          if (userData.isEmpty) {
            emit(LoginSuccess(redirectPath: OnboardingMainPanel.routeName));
          } else {
            emit(LoginSuccess(redirectPath: SplashView.routeName));
          }
        } else {
          emit(LoginFailure("Invalid email or password"));
          return;
        }
      } on AuthApiException catch (e) {
        emit(LoginFailure(e.message));
      } catch (e) {
        emit(LoginFailure(e.toString()));
      }
    });
  }
}
