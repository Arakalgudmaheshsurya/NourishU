import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_cubits/theme_cubit.dart';
import 'package:nourishu_ai/core_cubits/user_session_cubit.dart';
import 'package:nourishu_ai/features/authentication/change_password/presentation/change_password.dart';
import 'package:nourishu_ai/features/authentication/login/bloc/login_bloc.dart'
    show LoginBloc;
import 'package:nourishu_ai/features/authentication/login/login_view.dart';
import 'package:nourishu_ai/features/authentication/signup/presentation/signup_view.dart';
import 'package:nourishu_ai/features/authentication/signup/presentation/widgets/university_selector.dart';
import 'package:nourishu_ai/features/dashboard/presentation/dashboard_view.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_bloc.dart';
import 'package:nourishu_ai/features/nutritional_intake/repository/nutritional_repo.dart';
import 'package:nourishu_ai/features/onboarding/presentation/onboarding_main.dart';
import 'package:nourishu_ai/features/pantry/bloc/pantry_bloc.dart';
import 'package:nourishu_ai/features/pantry/presentation/pantry_view.dart';
import 'package:nourishu_ai/features/pantry_staff/presentation/pantry_staff_view.dart';
import 'package:nourishu_ai/features/settings/presentation/settings_view.dart';
import 'package:nourishu_ai/features/splash/splash_view.dart';
import 'package:nourishu_ai/utils/theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: "https://xusjkvqlhrcwsxgfmcdj.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inh1c2prdnFsaHJjd3N4Z2ZtY2RqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc5NTM5NzYsImV4cCI6MjA3MzUyOTk3Nn0.ki26pm_EuNMtxvax6VvC9B3aPDRJWI9ml2cSjMFx5sg",
  );
  runApp(const MyApp());
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LoginBloc()),

        BlocProvider(create: (context) => ThemeCubit()),
        BlocProvider(create: (context) => UserSessionCubit()),
        BlocProvider(
          create: (context) =>
              PantryBloc(context: context)..add(PantryLoadEvent()),
        ),
        // BlocProvider(
        //   create: (context) =>
        //       NutrientsIntakeBloc(SupabaseNutrientsIntakeRepository(supabase)),
        // ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'NourishU',
            debugShowCheckedModeBanner: false,
            theme: BrandTheme.light,
            darkTheme: BrandTheme.dark,
            themeMode: themeState,
            routes: {
              SplashView.routeName: (context) => const SplashView(),
              LoginView.routeName: (context) => const LoginView(),
              SignupView.routeName: (context) => const SignupView(),
              UniversitySelector.routeName: (context) =>
                  const UniversitySelector(),
              OnboardingMainPanel.routeName: (context) => OnboardingMainPanel(),
              PantryView.routeName: (context) => PantryView(),
              DashboardView.routeName: (context) => const DashboardView(),
              SettingsView.routeName: (context) => const SettingsView(),
              PantryStaffView.routeName: (context) => PantryStaffView(),
              ChangePassword.path: (context) => ChangePassword(),
            },
            initialRoute: SplashView.routeName,
          );
        },
      ),
    );
  }
}
