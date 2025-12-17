import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:nourishu_ai/features/onboarding/cubit/onboarding_data_cubit.dart';
import 'package:nourishu_ai/features/onboarding/model/onboarding_model.dart';
import 'package:nourishu_ai/utils/constants.dart';

class OnboardingP2 extends HookWidget {
  const OnboardingP2({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingDataCubit, OnboardingModel>(
      builder: (context, state) {
        return Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "What are your preferences?",
                style: Theme.of(context).textTheme.bodyMedium!,
              ),
              SizedBox(height: 32),
              //
              Expanded(
                child: GridView.builder(
                  itemCount: dietPreferencesOptions.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 3,
                  ),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        context.read<OnboardingDataCubit>().updatePreferences(
                          dietPreferencesOptions[index],
                        );
                      },
                      child: Card(
                        color:
                            state.dietPreferences.contains(
                              dietPreferencesOptions[index],
                            )
                            ? Theme.of(context).secondaryHeaderColor
                            : Colors.transparent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Theme.of(context).primaryColor,
                            width: 0.5,
                          ),
                        ),
                        child: Center(
                          child: Text(dietPreferencesOptions[index]),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
