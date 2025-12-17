import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:heroicons/heroicons.dart';
import 'package:nourishu_ai/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:nourishu_ai/features/homepage/presentation/home_view.dart';
import 'package:nourishu_ai/features/more/presentation/more_options_view.dart';
import 'package:nourishu_ai/features/pantry_combo/presentation/pantry_combo_view.dart';

class DashboardView extends HookWidget {
  const DashboardView({super.key});
  static String routeName = 'dashboard';

  @override
  Widget build(BuildContext context) {
    var pageController = usePageController();
    return BlocProvider(
      create: (context) => DashboardCubit(),
      child: BlocBuilder<DashboardCubit, int>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: const Text('NourishU')),
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: PageView(
                onPageChanged: (page) {
                  context.read<DashboardCubit>().changePage(page);
                },
                controller: pageController,
                children: [HomeView(), PantryComboView(), MoreOptionsView()],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: state,
              onDestinationSelected: (index) {
                context.read<DashboardCubit>().changePage(index);
                pageController.jumpToPage(index);
              },
              destinations: [
                NavigationDestination(
                  icon: HeroIcon(HeroIcons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: HeroIcon(HeroIcons.shoppingBag),
                  label: 'Pantry',
                ),
                NavigationDestination(
                  icon: HeroIcon(HeroIcons.ellipsisHorizontalCircle),
                  label: 'More',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
