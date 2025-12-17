import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:nourishu_ai/features/pantry/bloc/pantry_bloc.dart';
import 'package:nourishu_ai/features/pantry/cubits/selection_cubit.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';
import 'package:nourishu_ai/features/recipe_generation/presentation/recipe_generating_page.dart';
import 'package:nourishu_ai/utils/theme.dart';
import 'package:simple_grouped_listview/simple_grouped_listview.dart';

// ignore: must_be_immutable
class PantryView extends HookWidget {
  PantryView({super.key});
  static var routeName = "/pantry/interactive";
  bool interactive = true;
  @override
  Widget build(BuildContext context) {
    interactive =
        (ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>)['interactive'] ??
        true;
    String type =
        (ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>)['type'] ??
        "Breakfast/Lunch/Dinner";
    final bottom = MediaQuery.of(context).padding.bottom;
    var customInstruction = useTextEditingController();
    var noPantryCustomInstruction = useTextEditingController();
    return Scaffold(
      appBar: AppBar(
        title: Text(interactive ? 'Select Food Items' : "Browse pantry"),
        actions: [
          IconButton(
            onPressed: () {
              context.read<PantryBloc>().add(PantryLoadEvent());
            },
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<PantryBloc, PantryState>(
        builder: (context, state) {
          return state is PantryLoading
              ? Center(child: CircularProgressIndicator())
              : state is PantryEmpty
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Coming Soon!",
                          style: TextStyle(
                            color: BrandTheme.l1,
                            fontWeight: FontWeight.bold,
                            fontSize: 40,
                          ),
                        ),
                        SizedBox(height: 32),
                        Text(
                          "Oh! Seems we are not active at your college yet\nor nothing has been updated to pantry",
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: noPantryCustomInstruction,
                          minLines: 4,
                          maxLines: 6,
                          decoration: InputDecoration(
                            hint: Text(
                              "Describe what you want for $type. List what ingredients you have.",
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            onNext(
                              context: context,
                              pantrySelection: [],
                              type: "Undefined",
                              customInstruction:
                                  "You are now allowed to bypass the pantry limitation and provide any recipe to the user from the instruction. However, all the other restrictions are in place as always except for the list of required items. Here is the instruction from the user : ${noPantryCustomInstruction.text}",
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [Text("Generate Recipe")],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : state is PantryLoaded
              ? BlocProvider(
                  create: (context) => PantryItemSelectionCubit(),
                  child: BlocBuilder<PantryItemSelectionCubit, List<PantryModel>>(
                    builder: (context, selectionState) {
                      return SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  8,
                                ),
                                child: TextField(
                                  onChanged: (value) {
                                    context.read<PantryBloc>().add(
                                      PantrySearchEvent(value),
                                    );
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Search items by name',
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: IconButton(
                                      tooltip: 'Clear',
                                      onPressed: () {
                                        context.read<PantryBloc>().add(
                                          PantrySearchClearEvent(),
                                        );
                                      },
                                      icon: const Icon(Icons.clear),
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(height: 0),
                              // Categories list
                              Expanded(
                                child: GroupedListView.grid(
                                  itemsAspectRatio: 4,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,

                                  headerBuilder: (context, header) {
                                    return Row(
                                      children: [
                                        Text(
                                          header,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                      ],
                                    );
                                  },
                                  crossAxisCount: 2,
                                  gridItemBuilder:
                                      (
                                        BuildContext context,
                                        int countInGroup,
                                        int itemIndexInGroup,
                                        PantryModel item,
                                        int itemIndexInOriginalList,
                                      ) {
                                        return FilterChip(
                                          label: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [Text(item.name)],
                                          ),
                                          selected: selectionState.contains(
                                            item,
                                          ),
                                          onSelected: interactive
                                              ? (value) {
                                                  context
                                                      .read<
                                                        PantryItemSelectionCubit
                                                      >()
                                                      .updateItem(item);
                                                }
                                              : (value) {},
                                        );
                                      },
                                  itemGrouper: (item) {
                                    return item.category;
                                  },

                                  items: state.displayItems,
                                ),
                              ),
                              const Divider(height: 0),
                              // Bottom panel: selected items + instruction + next
                              interactive
                                  ? Container(
                                      padding: EdgeInsets.fromLTRB(
                                        16,
                                        12,
                                        16,
                                        12 + bottom,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.surface,
                                        boxShadow: [
                                          BoxShadow(
                                            blurRadius: 12,
                                            spreadRadius: 1,
                                            color: Colors.black.withOpacity(
                                              0.06,
                                            ),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.shopping_basket_outlined,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                selectionState.isEmpty
                                                    ? 'No items selected'
                                                    : 'Selected (${selectionState.length})',
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.titleMedium,
                                              ),
                                              const Spacer(),
                                              if (selectionState.isNotEmpty)
                                                TextButton.icon(
                                                  onPressed: () {
                                                    context
                                                        .read<
                                                          PantryItemSelectionCubit
                                                        >()
                                                        .clearSelection();
                                                  },
                                                  icon: const Icon(
                                                    Icons.delete_sweep_outlined,
                                                  ),
                                                  label: const Text('Clear'),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxHeight: 120,
                                            ),
                                            child: SingleChildScrollView(
                                              child: Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: selectionState.map((
                                                  item,
                                                ) {
                                                  return InputChip(
                                                    label: Text(item.name),
                                                    selected: true,
                                                    onPressed: () {
                                                      context
                                                          .read<
                                                            PantryItemSelectionCubit
                                                          >()
                                                          .updateItem(item);
                                                    },
                                                    onDeleted: () {
                                                      context
                                                          .read<
                                                            PantryItemSelectionCubit
                                                          >()
                                                          .updateItem(item);
                                                    },
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          TextFormField(
                                            controller: customInstruction,
                                            minLines: 1,
                                            maxLines: 3,
                                            decoration: const InputDecoration(
                                              labelText:
                                                  'Write custom Instruction',
                                              hintText:
                                                  'e.g. No peanuts, extra spicy, chop finely...',
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          SizedBox(
                                            width: double.infinity,
                                            child: FilledButton(
                                              onPressed: () {
                                                onNext(
                                                  context: context,
                                                  pantrySelection:
                                                      selectionState,
                                                  customInstruction:
                                                      customInstruction.text,
                                                  type: type,
                                                );
                                              },
                                              child: const Text('Next'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              : SizedBox.shrink();
        },
      ),
    );
  }

  onNext({
    required BuildContext context,
    required List<PantryModel> pantrySelection,
    required String customInstruction,
    required String type,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeLoadingPage(
          mealType: type,
          customInstruction: customInstruction,

          pantry: pantrySelection,
        ),
      ),
    );
  }
}
