import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:nourishu_ai/features/onboarding/cubit/onboarding_controller_dart_cubit.dart';
import 'package:nourishu_ai/features/onboarding/cubit/onboarding_data_cubit.dart';
import 'package:nourishu_ai/features/onboarding/model/onboarding_model.dart';
import 'package:nourishu_ai/features/onboarding/presentation/pages/onboarding_p1.dart';
import 'package:nourishu_ai/features/onboarding/presentation/pages/onboarding_p2.dart';
import 'package:nourishu_ai/features/onboarding/presentation/pages/onboarding_p3.dart';
import 'package:nourishu_ai/features/onboarding/presentation/pages/onboarding_p4.dart';
import 'package:nourishu_ai/features/splash/splash_view.dart';
import 'package:nourishu_ai/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingMainPanel extends HookWidget {
  OnboardingMainPanel({super.key, this.model});
  final GlobalKey<FormState> _formKey1 = GlobalKey<FormState>();
  // final GlobalKey<FormState> _formKey2 = GlobalKey<FormState>();
  // final GlobalKey<FormState> _formKey3 = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey4 = GlobalKey<FormState>();
  final OnboardingModel? model;

  static var routeName = 'onboarding';
  @override
  Widget build(BuildContext context) {
    var pageController = usePageController();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => OnboardingControllerCubit()),
        BlocProvider(
          create: (context) =>
              OnboardingDataCubit()..updateData(model ?? OnboardingModel()),
        ),
      ],
      child: BlocBuilder<OnboardingDataCubit, OnboardingModel>(
        builder: (context, onboardingState) {
          return BlocConsumer<OnboardingControllerCubit, int>(
            listener: (context, state) {
              pageController.jumpToPage(state);
            },
            builder: (context, state) {
              return Scaffold(
                appBar: AppBar(title: Text("NourishU"), centerTitle: true),

                body: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hi! Bibek,",
                        style: Theme.of(context).textTheme.headlineMedium!
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: PageView(
                          controller: pageController,
                          children: [
                            OnboardingP1(
                              formKey: _formKey1,
                              model: onboardingState,
                            ),
                            OnboardingP2(),
                            OnboardingP3(),
                            OnboardingP4(
                              formKey: _formKey4,
                              model: onboardingState,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                bottomNavigationBar: Container(
                  height: 50,
                  margin: EdgeInsets.fromLTRB(4, 4, 4, 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Theme.of(context).primaryColor.withAlpha(50),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton.icon(
                        onPressed: state > 0
                            ? () {
                                context
                                    .read<OnboardingControllerCubit>()
                                    .previousPage();
                              }
                            : null,
                        label: Text("Previous"),
                        icon: Icon(Icons.arrow_back_ios_new_rounded),
                      ),
                      Row(
                        children: [
                          for (int i = 0; i < 4; i++)
                            Container(
                              height: 5,
                              width: state == i ? 10 : 5,
                              margin: EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(360),
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          if (state == 3) {
                            log(
                              context
                                  .read<OnboardingDataCubit>()
                                  .state
                                  .toJson()
                                  .toString(),
                            );
                            User user = supabase.auth.currentUser!;

                            try {
                              Map<String, dynamic> data =
                                  context
                                      .read<OnboardingDataCubit>()
                                      .state
                                      .toJson()
                                    ..addEntries([
                                      MapEntry("email", user.email),
                                      MapEntry(
                                        "username",
                                        user.email!.split("@").first,
                                      ),
                                      MapEntry(
                                        "fullname",
                                        user.userMetadata!["fullname"],
                                      ),
                                      MapEntry("user_id", user.id),
                                    ]);

                              // log(data.toString());
                              var response = await supabase
                                  .from("users")
                                  .upsert(data, onConflict: "user_id");
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                SplashView.routeName,
                                (back) => false,
                              );
                            } catch (e) {
                              log(e.toString());
                            }
                            return;
                          }
                          switch (state) {
                            case 0:
                              if (_formKey1.currentState!.validate()) {
                                context
                                    .read<OnboardingControllerCubit>()
                                    .nextPage();
                              }
                              break;
                            case 1:
                              context
                                  .read<OnboardingControllerCubit>()
                                  .nextPage();

                              break;
                            case 2:
                              context
                                  .read<OnboardingControllerCubit>()
                                  .nextPage();

                              break;
                            case 3:
                              if (_formKey4.currentState!.validate()) {
                                context
                                    .read<OnboardingControllerCubit>()
                                    .nextPage();
                              }
                              break;
                          }
                        },
                        label: Text("Next"),
                        icon: Icon(Icons.arrow_forward_ios_rounded),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
