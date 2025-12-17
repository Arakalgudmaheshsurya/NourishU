import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/recipe_generation/cubit/like_cubit.dart';
import 'package:nourishu_ai/features/recipe_generation/models/recipe_response.dart';
import 'package:nourishu_ai/main.dart';
// Assumes you have the following models available from your codebase:
// import 'recipe_api_models.dart';
// Using class names from the canvas models: Recipe, StepInstruction, InteractiveInstruction

class RecipePagerPage extends StatefulWidget {
  final List<Recipe> recipes;
  final String title;

  const RecipePagerPage({
    super.key,
    required this.recipes,
    this.title = 'Recipes',
  });

  @override
  State<RecipePagerPage> createState() => _RecipePagerPageState();
}

class _RecipePagerPageState extends State<RecipePagerPage> {
  late final PageController _controller;

  // Track ingredient and step completion per recipe index
  final Map<int, Set<int>> _checkedIngredients =
      {}; // recipeIndex -> set of ingredient indices
  final Map<int, Set<int>> _completedSteps =
      {}; // recipeIndex -> set of step indices

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipes = widget.recipes.take(3).toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.title), centerTitle: true),
      body: Column(
        children: [
          const SizedBox(height: 8),
          _Header(recipes: recipes),
          const SizedBox(height: 8),
          Expanded(
            child: Builder(
              builder: (context) {
                return PageView.builder(
                  controller: _controller,
                  itemCount: recipes.length,
                  itemBuilder: (context, index) => _RecipePage(
                    recipe: recipes[index],
                    recipeIndex: index,
                    checkedIngredients: _checkedIngredients[index] ?? <int>{},
                    completedSteps: _completedSteps[index] ?? <int>{},
                    onToggleIngredient: (i) {
                      setState(() {
                        _checkedIngredients.putIfAbsent(index, () => <int>{});
                        if (_checkedIngredients[index]!.contains(i)) {
                          _checkedIngredients[index]!.remove(i);
                        } else {
                          _checkedIngredients[index]!.add(i);
                        }
                      });
                    },
                    onToggleStep: (i) {
                      setState(() {
                        _completedSteps.putIfAbsent(index, () => <int>{});
                        if (_completedSteps[index]!.contains(i)) {
                          _completedSteps[index]!.remove(i);
                        } else {
                          _completedSteps[index]!.add(i);
                        }
                      });
                    },
                    onStartInteractive: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Interactive cooking is coming soon'),
                        ),
                      );
                    },
                    onSaveNutrients: () async {
                      ScaffoldMessengerState scaffoldMessengerState =
                          ScaffoldMessenger.of(context);
                      log("message");
                      try {
                        Map<String, Object> data = {
                          "calories": recipes[index]
                              .nutritionalEstimate
                              .caloriesPerServing,
                          "fat": recipes[index].nutritionalEstimate.fatGrams,
                          "protein":
                              recipes[index].nutritionalEstimate.proteinGrams,
                          "carbs":
                              recipes[index].nutritionalEstimate.carbsGrams,
                          "user": supabase.auth.currentUser!.id,
                          "dish_name": recipes[index].dishName,
                          "dish_id": recipes[index].id,
                        };
                        final response = await supabase
                            .from('nutrients_intake')
                            .select('id')
                            .match(data)
                            .limit(1);

                        bool alreadyExists = false;

                        bool shouldUpload = true;
                        if (response.isNotEmpty) {
                          alreadyExists = true;
                          shouldUpload = false;
                        } else {
                          alreadyExists = false;
                          shouldUpload = true;
                        }

                        if (alreadyExists) {
                          shouldUpload = await showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text("Alert"),
                                content: Text(
                                  "It looks like the same nutrients intake for this recipe is already saved. Do you want to save again?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context, false);
                                    },
                                    child: Text("No"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context, true);
                                    },
                                    child: Text("Yes"),
                                  ),
                                ],
                              );
                            },
                          );
                        }

                        if (shouldUpload) {
                          await supabase.from("nutrients_intake").insert(data);
                        }

                        if (mounted) {
                          scaffoldMessengerState.showSnackBar(
                            SnackBar(content: Text("Nutritions saved")),
                          );
                        }
                      } catch (e) {
                        log("Error : $e");
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          _Dots(controller: _controller, count: recipes.length),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final List<Recipe> recipes;
  const _Header({required this.recipes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Text(
            'Swipe to browse',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Spacer(),
          _MiniMeta(recipes: recipes),
        ],
      ),
    );
  }
}

class _MiniMeta extends StatelessWidget {
  final List<Recipe> recipes;
  const _MiniMeta({required this.recipes});

  @override
  Widget build(BuildContext context) {
    int totalMins = 0;
    for (final r in recipes) {
      totalMins += r.totalTimeMinutes;
    }
    return Row(
      children: [
        const Icon(Icons.timer_outlined, size: 18),
        const SizedBox(width: 6),
        Text('${recipes.length} recipes • ~${totalMins}m total'),
      ],
    );
  }
}

class _Dots extends StatefulWidget {
  final PageController controller;
  final int count;
  const _Dots({required this.controller, required this.count});

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> {
  double _page = 0;
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  void _onScroll() {
    setState(() => _page = widget.controller.page ?? 0);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.count, (i) {
        final active = (i - _page).abs() < 0.5;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}

class _RecipePage extends StatelessWidget {
  final Recipe recipe;
  final int recipeIndex;
  final Set<int> checkedIngredients;
  final Set<int> completedSteps;
  final void Function(int idx) onToggleIngredient;
  final void Function(int idx) onToggleStep;
  final VoidCallback onStartInteractive;
  final VoidCallback onSaveNutrients;

  const _RecipePage({
    required this.recipe,
    required this.recipeIndex,
    required this.checkedIngredients,
    required this.completedSteps,
    required this.onToggleIngredient,
    required this.onToggleStep,
    required this.onStartInteractive,
    required this.onSaveNutrients,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TitleBar(recipe: recipe),
              const SizedBox(height: 12),
              _MetaChips(recipe: recipe),
              const SizedBox(height: 12),
              _SummaryCards(
                recipe: recipe,
                onStartInteractive: onStartInteractive,
                onSaveNutrients: onSaveNutrients,
              ),
              const SizedBox(height: 16),
              _SectionTitle('Equipment'),
              const SizedBox(height: 6),
              _ChipWrap(items: recipe.equipment),
              const SizedBox(height: 16),
              _SectionTitle('Ingredients'),
              const SizedBox(height: 8),
              _IngredientsChecklist(
                items: recipe.ingredientsUsed
                    .map(
                      (e) =>
                          '${e.quantity} ${e.unit} ${e.name}${e.notes.isNotEmpty ? ' · ${e.notes}' : ''}',
                    )
                    .toList(),
                checked: checkedIngredients,
                onToggle: onToggleIngredient,
              ),
              const SizedBox(height: 16),
              _SectionTitle('Steps'),
              const SizedBox(height: 8),
              _StepsChecklist(
                steps: recipe.instructions,
                completed: completedSteps,
                onToggle: onToggleStep,
              ),
              const SizedBox(height: 16),
              _SectionTitle('Pro Tip'),
              const SizedBox(height: 6),
              _InfoCard(
                child: Text(recipe.proTip.isEmpty ? '—' : recipe.proTip),
              ),
              const SizedBox(height: 16),
              _SectionTitle('Serving Suggestion'),
              const SizedBox(height: 6),
              _InfoCard(
                child: Text(
                  recipe.servingSuggestion.isEmpty
                      ? '—'
                      : recipe.servingSuggestion,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _TitleBar extends StatelessWidget {
  final Recipe recipe;
  const _TitleBar({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.dishName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(recipe.description, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _Badge(text: recipe.cuisine),
            Spacer(),
            BlocProvider(
              create: (context) => LikeCubit()..loadInitial(recipe.id),
              child: BlocBuilder<LikeCubit, bool?>(
                builder: (context, state) {
                  return state == null
                      ? IconButton(
                          onPressed: null,
                          icon: CircularProgressIndicator(
                            constraints: BoxConstraints(
                              minHeight: 16,
                              minWidth: 16,
                            ),
                            strokeWidth: 2,
                          ),
                        )
                      : IconButton(
                          onPressed: () {
                            context.read<LikeCubit>().toggleLike(recipe.id);
                          },
                          icon: state
                              ? Icon(Icons.favorite_rounded)
                              : Icon(Icons.favorite_outline_outlined),
                        );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetaChips extends StatelessWidget {
  final Recipe recipe;
  const _MetaChips({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final items = <String>[
      recipe.course,
      '${recipe.totalTimeMinutes} min',
      'Serves ${recipe.servings}',
      _titleCase(recipe.difficulty.name),
    ];
    final tags = [...recipe.tags];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final m in items) _Pill(text: m, icon: Icons.info_outline),
        for (final t in tags) _Pill(text: t, icon: Icons.tag),
      ],
    );
  }
}

class _SummaryCards extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onStartInteractive;
  final VoidCallback onSaveNutrients;
  const _SummaryCards({
    required this.recipe,
    required this.onStartInteractive,
    required this.onSaveNutrients,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle('Timing'),
              const SizedBox(height: 6),
              _KeyValue('Prep', '${recipe.prepTimeMinutes} min'),
              _KeyValue('Cook', '${recipe.cookTimeMinutes} min'),
              const Divider(),
              _KeyValue('Total', '${recipe.totalTimeMinutes} min'),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onStartInteractive,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start Interactive Cooking'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle('Nutrition (per serving)'),
              const SizedBox(height: 6),
              _KeyValue(
                'Calories',
                '${recipe.nutritionalEstimate.caloriesPerServing} kcal',
              ),
              _KeyValue(
                'Protein',
                '${recipe.nutritionalEstimate.proteinGrams} g',
              ),
              _KeyValue('Carbs', '${recipe.nutritionalEstimate.carbsGrams} g'),
              _KeyValue('Fats', '${recipe.nutritionalEstimate.fatGrams} g'),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onSaveNutrients,
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: const Text('Save Nutrients Intake'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IngredientsChecklist extends StatelessWidget {
  final List<String> items;
  final Set<int> checked;
  final void Function(int idx) onToggle;
  const _IngredientsChecklist({
    required this.items,
    required this.checked,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final isChecked = checked.contains(i);
          return CheckboxListTile(
            value: isChecked,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(items[i]),
            onChanged: (_) => onToggle(i),
          );
        },
      ),
    );
  }
}

class _StepsChecklist extends StatelessWidget {
  final List<StepInstruction> steps;
  final Set<int> completed;
  final void Function(int idx) onToggle;
  const _StepsChecklist({
    required this.steps,
    required this.completed,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: steps.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final step = steps[i];
          final done = completed.contains(i);
          return CheckboxListTile(
            value: done,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text('Step ${step.step}: ${step.description}'),
            onChanged: (_) => onToggle(i),
          );
        },
      ),
    );
  }
}

// ---------------- UI utilities -----------------

class _Pill extends StatelessWidget {
  final String text;
  final IconData icon;
  const _Pill({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 14), const SizedBox(width: 6), Text(text)],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.primary),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

class _ChipWrap extends StatelessWidget {
  final List<String> items;
  const _ChipWrap({required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((e) => Chip(label: Text(e))).toList(),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: const EdgeInsets.all(16.0), child: child),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String text;
  const _CardTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _KeyValue extends StatelessWidget {
  final String label;
  final String value;
  const _KeyValue(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

String _titleCase(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1);
}
