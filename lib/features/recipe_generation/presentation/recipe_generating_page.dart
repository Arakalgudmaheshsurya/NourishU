import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_cubits/user_session_cubit.dart';
import 'package:nourishu_ai/core_models/user_session_model.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';
import 'package:nourishu_ai/features/recipe_generation/cubit/recipe_gen_cubit.dart';
import 'package:nourishu_ai/features/recipe_generation/cubit/recipe_gen_state.dart';
import 'package:nourishu_ai/features/recipe_generation/presentation/recipe_error_view.dart';
import 'package:nourishu_ai/features/recipe_generation/presentation/recipe_page.dart';
import 'package:nourishu_ai/features/recipe_generation/recipe_repo.dart';
import 'package:nourishu_ai/utils/prompt_generator.dart';

class RecipeLoadingPage extends StatelessWidget {
  final List<PantryModel> pantry;
  final String mealType;
  final String customInstruction;
  const RecipeLoadingPage({
    super.key,
    required this.pantry,
    required this.mealType,
    required this.customInstruction,
  });

  @override
  Widget build(BuildContext context) {
    final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 20)));
    final repo = GeminiRecipeRepository(
      dio,
      apiKey: "AIzaSyBvxbOB_hE_braDgogjpeCOL_kdnJmxSUI",
    );
    return BlocBuilder<UserSessionCubit, UserSessionModel?>(
      builder: (context, user) {
        return BlocProvider(
          create: (context) => RecipeGenCubit(repo)
            ..generate(
              pantry: pantry,
              user: user!,
              mealType: mealType,
              min: 3,
              max: 5,
              promptBuilder:
                  ({
                    required ingredients,
                    required user,
                    required mealType,
                    required min,
                    required max,
                    String? customInstructions,
                  }) {
                    // Call your existing RecipePromptGenerator here:
                    return RecipePromptGenerator.buildPrompt(
                      ingredients: ingredients,
                      profile: user,
                      mealType: mealType,
                      customInstructions: customInstructions,
                      units: "imperial",
                      max: 5,
                      min: 3,
                    );
                  },
            ),
          child: BlocConsumer<RecipeGenCubit, RecipeGenState>(
            listener: (context, state) {
              if (state is RecipeGenSuccess) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        RecipePagerPage(recipes: state.recipes),
                  ),
                );
              } else {
                log(state.toString());
              }
            },
            builder: (context, state) {
              return Scaffold(
                appBar: AppBar(),
                body: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView(
                    // crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      state is RecipeGenLoading
                          ? Center(child: CircularProgressIndicator())
                          : state is RecipeGenFailure
                          ? RecipeErrorView(error: state.errors)
                          : Text("No failure"),
                      Text(
                        'Your Selection',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: pantry
                            .map(
                              (p) => Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(p.name),
                                deleteIcon: const Icon(
                                  Icons.done,
                                  size: 16,
                                  color: Colors.green,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your Instructions',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        customInstruction == ""
                            ? "No instructions provided"
                            : customInstruction,
                      ),
                      const SizedBox(height: 8),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 8),
                          ListTile(
                            leading: CircleAvatar(
                              child: Icon(Icons.fitness_center_rounded),
                            ),
                            title: Text("Goals"),
                            subtitle: Text(
                              user!.goals
                                  .toString()
                                  .replaceAll("[", "")
                                  .replaceAll("]", "")
                                  .replaceAll('"', "")
                                  .toUpperCase(),
                            ),
                          ),
                          SizedBox(height: 8),
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.red,
                              child: Icon(Icons.no_meals_rounded),
                            ),
                            title: Text("Allergies"),
                            subtitle: Text(
                              user.allergies
                                  .toString()
                                  .replaceAll("[", "")
                                  .replaceAll("]", "")
                                  .replaceAll('"', "")
                                  .toUpperCase(),
                            ),
                          ),
                          SizedBox(height: 8),
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.orange,
                              child: Icon(Icons.thumb_down_alt_rounded),
                            ),
                            title: Text("Dislikes"),
                            subtitle: Text(
                              user.excludes
                                  .toString()
                                  .replaceAll("[", "")
                                  .replaceAll("]", "")
                                  .replaceAll('"', "")
                                  .toUpperCase(),
                            ),
                          ),
                          SizedBox(height: 8),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _RetryRow extends StatelessWidget {
  final VoidCallback onRetry;
  final List<String> errors;
  const _RetryRow({required this.onRetry, required this.errors});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (errors.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              errors.join('\n'),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ],
    );
  }
}
