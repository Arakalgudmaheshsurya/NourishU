import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_cubits/user_session_cubit.dart';
import 'package:nourishu_ai/core_models/user_session_model.dart';
import 'package:nourishu_ai/features/authentication/login/login_view.dart';
import 'package:nourishu_ai/features/dashboard/presentation/dashboard_view.dart';
import 'package:nourishu_ai/features/onboarding/presentation/onboarding_main.dart';
import 'package:nourishu_ai/main.dart';
import 'package:nourishu_ai/utils/local_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashView extends StatefulWidget {
  static String routeName = "splash";

  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  checkUserData() async {
    String? access = await LocalAppStorage().getAccessToken();
    String? refresh = await LocalAppStorage().getRefreshToken();

    String path = LoginView.routeName;

    if (access != null &&
        refresh != null &&
        access.isNotEmpty &&
        refresh.isNotEmpty) {
      try {
        AuthResponse response = await supabase.auth.refreshSession(refresh);
        if (response.session != null && response.user != null) {
          String accessToken = response.session!.accessToken;
          String refreshToken = response.session!.refreshToken ?? "";
          await LocalAppStorage().saveTokens(accessToken, refreshToken);
          path = DashboardView.routeName;

          try {
            var userData = (await supabase
                .from("users")
                .select()
                .eq("user_id", response.user!.id)
                .limit(1))[0];
            context.read<UserSessionCubit>().updateUserSession(
              UserSessionModel.fromJson(userData),
            );
          } catch (e) {
            path = OnboardingMainPanel.routeName;
          }
        } else {
          await LocalAppStorage().clearTokens();
          path = LoginView.routeName;
        }
      } catch (e) {
        await LocalAppStorage().clearTokens();
        path = LoginView.routeName;
      }
    }
    await Future.delayed(Duration(seconds: 3)).then((value) {
      Navigator.pushNamedAndRemoveUntil(context, path, (back) => false);
    });
  }

  @override
  void initState() {
    super.initState();
    checkUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.4),
              Theme.of(context).colorScheme.secondary.withOpacity(0.8),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(),
              Text(
                "NourishU AI",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text("Your nourishment partner"),
              Spacer(),
              SizedBox(
                width: 150,
                height: 2,
                child: LinearProgressIndicator(
                  color: Colors.white,

                  backgroundColor: Colors.green,
                ),
              ),
              SizedBox(height: 8),
              Text("Loading...", style: TextStyle(color: Colors.white)),
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
