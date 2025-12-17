import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:nourishu_ai/features/onboarding/cubit/onboarding_data_cubit.dart';
import 'package:nourishu_ai/features/onboarding/model/onboarding_model.dart';
import 'package:nourishu_ai/utils/constants.dart';

class OnboardingP4 extends HookWidget {
  const OnboardingP4({super.key, required this.formKey, required this.model});
  final OnboardingModel model;

  final GlobalKey<FormState> formKey;
  @override
  Widget build(BuildContext context) {
    var includes = useTextEditingController(
      text: model.includes.join(',') ?? "",
    );
    var excludes = useTextEditingController(
      text: model.excludes.join(',') ?? "",
    );
    var goal = useTextEditingController(text: model.goals.join(',') ?? "");
    var skills = useTextEditingController(text: model.cookingSkills ?? "");

    return Scaffold(
      body: Form(
        key: formKey,
        child: ListView(
          children: [
            Text(
              "Tell us what you want and what you don't want",
              style: Theme.of(context).textTheme.bodyMedium!,
            ),
            SizedBox(height: 32),
            TextFormField(
              controller: includes,
              decoration: const InputDecoration(
                labelText: 'What should be included in the recipe?',
              ),
              onChanged: (value) async {
                await context.read<OnboardingDataCubit>().updateData(
                  model.copyWith(includes: value.split(',')),
                );
                log(model.includes.join(','));
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: excludes,
              decoration: const InputDecoration(
                labelText: 'What should not be included in the recipe?',
              ),
              onChanged: (value) {
                context.read<OnboardingDataCubit>().updateData(
                  model.copyWith(excludes: value.split(',')),
                );
              },
            ),

            SizedBox(height: 16),
            TextFormField(
              controller: goal,
              decoration: const InputDecoration(labelText: 'Diet Goals'),
              onChanged: (value) {
                context.read<OnboardingDataCubit>().updateData(
                  model.copyWith(goals: value.split(',')),
                );
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: skills,
              decoration: const InputDecoration(
                labelText: 'How well do you cook? Describe it',
              ),
              onChanged: (value) {
                context.read<OnboardingDataCubit>().updateData(
                  model.copyWith(cookingSkills: value),
                );
              },
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
