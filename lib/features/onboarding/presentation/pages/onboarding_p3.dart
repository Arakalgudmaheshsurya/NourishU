import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:nourishu_ai/features/onboarding/cubit/onboarding_data_cubit.dart';
import 'package:nourishu_ai/features/onboarding/model/onboarding_model.dart';
import 'package:nourishu_ai/utils/constants.dart';

class OnboardingP3 extends HookWidget {
  const OnboardingP3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<OnboardingDataCubit, OnboardingModel>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Do you have any allergies?",
                style: Theme.of(context).textTheme.bodyMedium!,
              ),
              SizedBox(height: 32),
              //
              Expanded(
                child: GridView.builder(
                  itemCount: allergens.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 2,
                  ),
                  itemBuilder: (context, index) {
                    String allergen = allergens[index];
                    return GestureDetector(
                      onTap: () {
                        context.read<OnboardingDataCubit>().updateAllergies(
                          allergen,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withAlpha(120),
                          borderRadius: BorderRadius.horizontal(
                            left: index % 2 == 0
                                ? Radius.circular(360)
                                : Radius.circular(60),
                            right: index % 2 == 0
                                ? Radius.circular(60)
                                : Radius.circular(360),
                          ),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: state.allergies.contains(allergen),
                              onChanged: (_) {
                                context
                                    .read<OnboardingDataCubit>()
                                    .updateAllergies(allergen);
                              },
                            ),
                            Expanded(child: Text(allergen + index.toString())),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
