import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:nourishu_ai/features/pantry/bloc/pantry_bloc.dart';
import 'package:nourishu_ai/features/pantry/cubits/selection_cubit.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';
import 'package:nourishu_ai/features/pantry_staff/presentation/pantry_form.dart';

// ignore: must_be_immutable
class PantryStaffView extends HookWidget {
  const PantryStaffView({super.key});
  static var routeName = "/pantry/staff";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Pantry"),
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
              ? Center(child: Text("Pantry is empty"))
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
                              SizedBox(height: 15),
                              // Categories list
                              Expanded(
                                child: RefreshIndicator(
                                  onRefresh: () async {
                                    context.read<PantryBloc>().add(
                                      PantryLoadEvent(),
                                    );
                                    return;
                                  },
                                  child: ListView.separated(
                                    itemCount: state.displayItems.length,
                                    separatorBuilder: (context, index) {
                                      return SizedBox(height: 4);
                                    },
                                    itemBuilder: (context, index) {
                                      PantryModel item =
                                          state.displayItems[index];
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          expansionTileTheme:
                                              ExpansionTileThemeData(
                                                shape: RoundedRectangleBorder(
                                                  side: BorderSide.none,
                                                ),
                                              ),
                                        ),
                                        child: ExpansionTile(
                                          title: Text(item.name),
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child: Row(
                                                children: [
                                                  Text("enabled :"),
                                                  item.enabled
                                                      ? Icon(
                                                          Icons.done,
                                                          color: Colors.green,
                                                        )
                                                      : Icon(
                                                          Icons.cancel_outlined,
                                                          color: Colors.red,
                                                        ),
                                                ],
                                              ),
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            PantryFormView(
                                                              model: item,
                                                            ),
                                                      ),
                                                    );
                                                  },
                                                  child: Text("Edit"),
                                                ),
                                                SizedBox(width: 8),
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),
                                                  onPressed: () {},
                                                  child: Text("Delete"),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 8),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const Divider(height: 0),

                              // Bottom panel: selected items + instruction + next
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
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PantryFormView()),
            );
          },
          child: Text("Add new item"),
        ),
      ),
    );
  }
}
