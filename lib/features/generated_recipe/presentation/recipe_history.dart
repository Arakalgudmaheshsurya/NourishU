import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/generated_recipe/bloc/gen_list_bloc.dart';
import 'package:nourishu_ai/features/generated_recipe/generated_recipe_repo.dart';
import 'package:nourishu_ai/features/generated_recipe/models/saved_generation_model.dart';
import 'package:nourishu_ai/features/recipe_generation/models/recipe_response.dart';
import 'package:nourishu_ai/features/recipe_generation/presentation/recipe_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RecipeHistoryBlocPage extends StatefulWidget {
  const RecipeHistoryBlocPage({super.key});

  @override
  State<RecipeHistoryBlocPage> createState() => _RecipeHistoryBlocPageState();
}

class _RecipeHistoryBlocPageState extends State<RecipeHistoryBlocPage> {
  late final GenListBloc bloc;
  late final GenerationsRepo repo;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    repo = GenerationsRepo(Supabase.instance.client);
    bloc = GenListBloc(repo)..add(const GenListStarted());
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    bloc.close();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final threshold = 200.0;
    if (_scroll.position.pixels >=
        _scroll.position.maxScrollExtent - threshold) {
      bloc.add(const GenListLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Recipe History'),
          centerTitle: true,
        ),
        body: BlocListener<GenListBloc, GenListState>(
          listenWhen: (prev, curr) => curr is GenListOpenSuccess,
          listener: (context, state) async {
            if (state is GenListOpenSuccess) {
              final recipes = state.recipeRows
                  .map((row) => toRecipeFromDbRow(row))
                  .toList();
              if (!mounted) return;
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RecipePagerPage(recipes: recipes),
                ),
              );
            }
          },
          child: RefreshIndicator(
            onRefresh: () async => bloc.add(const GenListRefreshed()),
            child: BlocBuilder<GenListBloc, GenListState>(
              builder: (context, state) {
                if (state is GenListLoading || state is GenListInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is GenListFailure) {
                  return _FailureView(
                    message: state.message,
                    onRetry: () => bloc.add(const GenListStarted()),
                  );
                }
                final s = state as GenListLoaded;
                if (s.items.isEmpty) {
                  return _EmptyView(
                    onRefresh: () => bloc.add(const GenListRefreshed()),
                  );
                }
                return ListView.separated(
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  itemCount: s.items.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (i == s.items.length) {
                      if (!s.hasMore) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: s.loadingMore
                              ? const CircularProgressIndicator()
                              : OutlinedButton(
                                  onPressed: () =>
                                      bloc.add(const GenListLoadMore()),
                                  child: const Text('Load more'),
                                ),
                        ),
                      );
                    }
                    final item = s.items[i];
                    return _GenerationTile(
                      item: item,
                      onOpen: () => bloc.add(GenListOpenRequested(item.id)),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _FailureView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Could not load your history',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onRefresh;
  const _EmptyView({required this.onRefresh});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.menu_book_outlined, size: 48),
        const SizedBox(height: 8),
        const Text('No recipes yet'),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      ],
    ),
  );
}

class _GenerationTile extends StatelessWidget {
  final GenerationListItem item;
  final VoidCallback onOpen;
  const _GenerationTile({required this.item, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.history, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _formatDateTime(item.createdAt),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _StatusChip(status: item.status),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Pill(Icons.restaurant_menu, item.mealType ?? 'Meal'),
                  _Pill(Icons.layers_outlined, '${item.recipeCount} recipes'),
                  if (item.units != null) _Pill(Icons.straighten, item.units!),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in item.recipes.take(4))
                    Chip(
                      label: Text(r.dishName),
                      avatar: const Icon(Icons.local_dining, size: 16),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Open'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Pill(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Container(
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

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});
  @override
  Widget build(BuildContext context) {
    final ok = status.toLowerCase() == 'success';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ok
            ? Colors.green.withOpacity(0.12)
            : Colors.red.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.error_outline,
            size: 16,
            color: ok ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 6),
          Text(status),
        ],
      ),
    );
  }
}

Recipe toRecipeFromDbRow(Map<String, dynamic> row) {
  final ings = (row['recipe_ingredients'] as List? ?? [])
      .map(
        (e) => Ingredient(
          name: e['name'] as String,
          quantity: (e['quantity'] as num?)?.toDouble() ?? 0,
          unit: (e['unit'] as String?) ?? '',
          notes: (e['notes'] as String?) ?? '',
        ),
      )
      .toList();

  final steps =
      (row['instructions'] as List? ?? [])
          .map(
            (e) => StepInstruction(
              step: (e['step'] as num).toInt(),
              description: e['description'] as String,
            ),
          )
          .toList()
        ..sort((a, b) => a.step.compareTo(b.step));

  final iSteps =
      (row['interactive_instructions'] as List? ?? [])
          .map(
            (e) => InteractiveInstruction(
              step: (e['step'] as num).toInt(),
              description: e['description'] as String,
              durationSeconds: (e['duration_seconds'] as num?)?.toInt() ?? 0,
              type: stepTypeFromString(e['type']),
              startCue: (e['start_cue'] as String?) ?? '',
              endCue: (e['end_cue'] as String?) ?? '',
              dependsOn: (e['depends_on'] as num?)?.toInt(),
            ),
          )
          .toList()
        ..sort((a, b) => a.step.compareTo(b.step));

  // If you store nutrition in DB, map it here. Otherwise use zeros or compute from raw_response.
  final ne = NutritionalEstimate(
    caloriesPerServing: row['calories'] != null
        ? (row['calories'] as num).toDouble()
        : 0,
    proteinGrams: row['protein'] != null
        ? (row['protein'] as num).toDouble()
        : 0,
    carbsGrams: row['carbs'] != null ? (row['carbs'] as num).toDouble() : 0,
    fatGrams: row['fats'] != null ? (row['fats'] as num).toDouble() : 0,
  );

  final tags = ((row['tags'] as List?) ?? [])
      .cast<dynamic>()
      .map((e) => e.toString())
      .toList();
  final equipment = ((row['equipment'] as List?) ?? [])
      .cast<dynamic>()
      .map((e) => e.toString())
      .toList();

  return Recipe(
    id: row['id'] as String,
    dishName: row['dish_name'] as String,
    description: (row['description'] as String?) ?? '',
    cuisine: (row['cuisine'] as String?) ?? '',
    course: (row['course'] as String?) ?? 'Dinner',
    prepTimeMinutes: (row['prep_time_minutes'] as num?)?.toInt() ?? 0,
    cookTimeMinutes: (row['cook_time_minutes'] as num?)?.toInt() ?? 0,
    totalTimeMinutes: (row['total_time_minutes'] as num?)?.toInt() ?? 0,
    servings: (row['servings'] as num?)?.toInt() ?? 1,
    proTip: (row['pro_tip'] as String?) ?? '',
    servingSuggestion: (row['serving_suggestion'] as String?) ?? '',
    equipment: equipment,
    tags: tags,
    nutritionalEstimate: ne,
    ingredientsUsed: ings,
    instructions: steps,
    interactiveInstructions: iSteps,
    difficulty: Difficulty.unknown,
  );
}

String _formatDateTime(DateTime dt) =>
    '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} · ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
