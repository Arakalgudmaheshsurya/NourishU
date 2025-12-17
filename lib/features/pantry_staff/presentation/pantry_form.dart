import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:nourishu_ai/core_cubits/user_session_cubit.dart';
import 'package:nourishu_ai/features/pantry/bloc/pantry_bloc.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';
import 'package:nourishu_ai/features/pantry_staff/cubit/pantry_submission_cubit.dart';
import 'package:nourishu_ai/features/pantry_staff/cubit/pantry_upload_cubit.dart';
import 'package:nourishu_ai/main.dart';
import 'package:nourishu_ai/utils/constants.dart';

class PantryFormView extends HookWidget {
  PantryFormView({super.key, this.model});
  final PantryModel? model;

  // A global key to uniquely identify the Form widget and allow validation.
  final _formKey = GlobalKey<FormState>();

  final List<String> _types = ['Veg', 'Non-Veg', 'Vegan'];

  @override
  Widget build(BuildContext context) {
    final nameController = useTextEditingController(text: model?.name ?? "");
    final quantityController = useTextEditingController(
      text: model?.quantity.toString() ?? "",
    );
    final caloriesController = useTextEditingController(
      text: model?.calories.toString() ?? "",
    );
    final carbsController = useTextEditingController(
      text: model?.carbs.toString() ?? "",
    );
    final proteinController = useTextEditingController(
      text: model?.protein.toString() ?? "",
    );
    final fatsController = useTextEditingController(
      text: model?.fats.toString() ?? "",
    );
    final recheckDateController = useTextEditingController(
      text: model != null
          ? DateFormat("yyyy-MM-dd").format(model!.recheckDate)
          : "",
    );
    final categoryController = useTextEditingController(
      text: model?.category ?? foodCategories.first,
    );
    final unitController = useTextEditingController(
      text: model?.unit ?? foodUnits.first,
    );
    final typeController = useTextEditingController(
      text: model?.type ?? _types.first,
    );

    var enabled = useState(model?.enabled ?? true);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Pantry Item')),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => PantryFormDataCubit()),
          BlocProvider(create: (context) => PantrySubmissionCubit()),
        ],
        child: BlocBuilder<PantryFormDataCubit, PantryModel?>(
          builder: (context, state) {
            return BlocConsumer<PantrySubmissionCubit, PantrySubmissionState>(
              listener: (context, state) {
                if (state is PantrySubmissionSuccessState) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Submission successfull")),
                  );
                  context.read<PantryBloc>().add(PantryLoadEvent());
                }
              },
              builder: (context, submissionState) {
                return Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // --- Name Field ---
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Item Name',
                            hintText: 'e.g., Olive Oil',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter the item name.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // --- Category Dropdown ---
                        DropdownButtonFormField<String>(
                          initialValue: categoryController.text,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            hintText: 'Select a category',
                          ),
                          items: foodCategories.map((String category) {
                            return DropdownMenuItem<String>(
                              value: category,
                              child: Text(category),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            if (newValue != null) {
                              categoryController.text = newValue;
                            }
                          },
                          validator: (value) => value == null
                              ? 'Please select a category.'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // --- Type Dropdown ---
                        DropdownButtonFormField<String>(
                          initialValue: typeController.text,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                            hintText: 'Select the item type',
                          ),
                          items: _types.map((String type) {
                            return DropdownMenuItem<String>(
                              value: type,
                              child: Text(type),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            if (newValue != null) {
                              typeController.text = newValue;
                            }
                          },
                          validator: (value) =>
                              value == null ? 'Please select a type.' : null,
                        ),
                        const SizedBox(height: 16),

                        // --- Unit Dropdown ---
                        DropdownButtonFormField<String>(
                          initialValue: unitController.text,
                          decoration: const InputDecoration(
                            labelText: 'Unit',
                            hintText: 'Select the measurement unit',
                          ),
                          items: foodUnits.map((String unit) {
                            return DropdownMenuItem<String>(
                              value: unit,
                              child: Text(unit),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            if (newValue != null) {
                              unitController.text = newValue;
                            }
                          },
                          validator: (value) =>
                              value == null ? 'Please select a unit.' : null,
                        ),
                        const SizedBox(height: 16),

                        // --- Quantity Field ---
                        TextFormField(
                          controller: quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Quantity',
                            hintText: 'e.g., 6',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a quantity.';
                            }
                            if (int.tryParse(value) == null ||
                                int.parse(value) <= 0) {
                              return 'Please enter a valid positive number.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // --- Nutritional Information (in a Row) ---
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: caloriesController,
                                decoration: const InputDecoration(
                                  labelText: 'Calories',
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value != null &&
                                      value.isNotEmpty &&
                                      double.tryParse(value) == null) {
                                    return 'Invalid number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: carbsController,
                                decoration: const InputDecoration(
                                  labelText: 'Carbs (g)',
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value != null &&
                                      value.isNotEmpty &&
                                      double.tryParse(value) == null) {
                                    return 'Invalid number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: proteinController,
                                decoration: const InputDecoration(
                                  labelText: 'Protein (g)',
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value != null &&
                                      value.isNotEmpty &&
                                      double.tryParse(value) == null) {
                                    return 'Invalid number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: fatsController,
                                decoration: const InputDecoration(
                                  labelText: 'Fats (g)',
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value != null &&
                                      value.isNotEmpty &&
                                      double.tryParse(value) == null) {
                                    return 'Invalid number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // --- Recheck Date Field ---
                        TextFormField(
                          controller: recheckDateController,
                          decoration: const InputDecoration(
                            labelText: 'Recheck Date',
                            hintText: 'Select a date to recheck stock',
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          readOnly: true, // Prevents keyboard from appearing
                          onTap: () {
                            showDatePicker(
                              context: context,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(Duration(days: 360)),
                            ).then((value) {
                              if (value != null) {
                                recheckDateController.text = DateFormat(
                                  "yyyy-MM-dd",
                                ).format(value);
                              }
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a recheck date.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // --- Enabled Switch ---
                        SwitchListTile(
                          title: const Text('Item Enabled'),
                          value: enabled.value,
                          onChanged: (bool value) {
                            enabled.value = value;
                          },
                          secondary: Icon(
                            enabled.value
                                ? Icons.check_circle
                                : Icons.cancel_outlined,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // --- Submit Button ---
                        ElevatedButton(
                          onPressed: () async {
                            String name = nameController.text;
                            String category = categoryController.text;
                            String type = typeController.text;
                            String quantity = quantityController.text;
                            String unit = unitController.text;
                            String calories = caloriesController.text;
                            String carbs = carbsController.text;
                            String protein = proteinController.text;
                            String fats = fatsController.text;
                            String recheckDate = recheckDateController.text;
                            String university = context
                                .read<UserSessionCubit>()
                                .state!
                                .university;
                            String userId = context
                                .read<UserSessionCubit>()
                                .state!
                                .userId
                                .toString();
                            PantryModel submissionModel = PantryModel(
                              id: model?.id ?? "",
                              name: name,
                              category: category,
                              type: type,
                              unit: unit,
                              quantity: double.tryParse(quantity) ?? 0,
                              calories: double.tryParse(calories) ?? 0,
                              carbs: double.tryParse(carbs) ?? 0,
                              protein: double.tryParse(protein) ?? 0,
                              fats: double.tryParse(fats) ?? 0,
                              enabled: enabled.value,
                              recheckDate: DateTime.parse(recheckDate),
                              addedBy: userId,
                              university: university,
                            );
                            await context
                                .read<PantrySubmissionCubit>()
                                .uploadData(submissionModel);
                          },
                          child: submissionState is PantrySubmissionLoadingState
                              ? Center(child: CircularProgressIndicator())
                              : const Text('Add Item'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
