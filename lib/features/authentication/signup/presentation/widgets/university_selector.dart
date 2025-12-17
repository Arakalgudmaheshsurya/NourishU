import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/authentication/signup/cubits/university_search.dart';

class UniversitySelector extends StatelessWidget {
  const UniversitySelector({super.key});
  static String get routeName => 'university_selector';
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => UniversitySearchCubit(),
      child: BlocBuilder<UniversitySearchCubit, List<String>>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: const Text('Select University')),
            body: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search University',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    context.read<UniversitySearchCubit>().setSearchQuery(value);
                  },
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListView.builder(
                      itemCount: state.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: ListTile(
                            title: Text(state[index]),
                            onTap: () {
                              Navigator.pop(context, state[index]);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
