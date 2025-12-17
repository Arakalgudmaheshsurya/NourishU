import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:nourishu_ai/features/onboarding/cubit/onboarding_data_cubit.dart';
import 'package:nourishu_ai/features/onboarding/model/onboarding_model.dart';
import 'package:nourishu_ai/utils/constants.dart';
import 'package:nourishu_ai/utils/validators.dart';

class OnboardingP1 extends HookWidget {
  const OnboardingP1({super.key, required this.formKey, required this.model});

  final GlobalKey<FormState> formKey;
  final OnboardingModel model;

  @override
  Widget build(BuildContext context) {
    var gender = useTextEditingController(text: model.gender ?? genders[0]);
    var dob = useTextEditingController(text: model.dob?.toString() ?? "");
    var university = useTextEditingController(text: model.university ?? "");
    var weight = useTextEditingController(text: model.weight?.toString() ?? "");
    var targetWeight = useTextEditingController(
      text: model.targetWeight?.toString() ?? "",
    );
    var height = useTextEditingController(text: model.height?.toString() ?? "");
    return Scaffold(
      body: Form(
        key: formKey,
        child: ListView(
          children: [
            Text(
              "Let's get your basic informations first",
              style: Theme.of(context).textTheme.bodyMedium!,
            ),
            SizedBox(height: 32), //
            InkWell(
              onTap: () {
                showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                ).then((value) {
                  if (value != null) {
                    dob.text = DateFormat("MM/dd/yyyy").format(value);
                    context.read<OnboardingDataCubit>().updateData(
                      model.copyWith(dob: value),
                    );
                  } else {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("No date selected")));
                  }
                });
              },
              child: AbsorbPointer(
                child: TextFormField(
                  controller: dob,
                  readOnly: true,
                  validator: FormValidator.validateNotEmpty,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth',
                    hintText: "MM/dd/yyyy",
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, 'university_selector').then((
                  value,
                ) {
                  if (value != null) {
                    university.text = value as String;
                    if (value.isNotEmpty) {
                      formKey.currentState!.validate();
                    }
                    context.read<OnboardingDataCubit>().updateData(
                      model.copyWith(university: value),
                    );
                  }
                });
              },
              child: AbsorbPointer(
                absorbing: true,
                child: TextFormField(
                  controller: university,
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      formKey.currentState!.validate();
                    }
                  },
                  validator: FormValidator.validateNotEmpty,
                  // canRequestFocus: false,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'University',
                    hintText: "Select University",
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField(
              initialValue: gender.text,
              items: genders
                  .map(
                    (element) =>
                        DropdownMenuItem(value: element, child: Text(element)),
                  )
                  .toList(),
              validator: FormValidator.validateNotEmpty,
              decoration: const InputDecoration(
                labelText: 'Gender',
                hintText: "Select Gender",
              ),
              onChanged: (value) {
                if ((value?.length ?? 0) > 0) {
                  formKey.currentState!.validate();
                }
                if (value != null) {
                  gender.text = value;
                  context.read<OnboardingDataCubit>().updateData(
                    model.copyWith(gender: value),
                  );
                }
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: weight,
              validator: FormValidator.validateNumeric,
              onChanged: (value) {
                if (value.isNotEmpty) {
                  formKey.currentState!.validate();
                }
                context.read<OnboardingDataCubit>().updateData(
                  model.copyWith(weight: double.tryParse(value) ?? 0),
                );
              },

              decoration: const InputDecoration(
                labelText: 'Weight',
                hintText: "Current Weight",
                suffixIcon: Text("lb"),
              ),
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: targetWeight,
              validator: FormValidator.validateNumeric,
              onChanged: (value) {
                if (value.isNotEmpty) {
                  formKey.currentState!.validate();
                }
                context.read<OnboardingDataCubit>().updateData(
                  model.copyWith(targetWeight: double.tryParse(value) ?? 0),
                );
              },

              decoration: const InputDecoration(
                labelText: 'Target Weight',
                hintText: "Target Weight",
                suffixIcon: Text("lb"),
              ),
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: height,
              validator: FormValidator.validateNumeric,
              onChanged: (value) {
                if (value.isNotEmpty) {
                  formKey.currentState!.validate();
                }
                context.read<OnboardingDataCubit>().updateData(
                  model.copyWith(height: double.tryParse(value) ?? 0),
                );
              },
              decoration: const InputDecoration(
                labelText: 'Height',
                hintText: "Height",
                suffixIcon: Text("ft"),
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
