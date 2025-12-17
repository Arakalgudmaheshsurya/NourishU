import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroicons/heroicons.dart';
import 'package:nourishu_ai/core_cubits/user_session_cubit.dart';
import 'package:nourishu_ai/core_models/user_session_model.dart';
import 'package:nourishu_ai/features/authentication/change_password/presentation/change_password.dart';
import 'package:nourishu_ai/features/generated_recipe/presentation/recipe_history.dart';
import 'package:nourishu_ai/features/nutritional_intake/presentation/nutritional_intake_view.dart';
import 'package:nourishu_ai/features/nutritional_intake/repository/nutritional_repo.dart';
import 'package:nourishu_ai/features/onboarding/model/onboarding_model.dart';
import 'package:nourishu_ai/features/onboarding/presentation/onboarding_main.dart';
import 'package:nourishu_ai/features/pantry_staff/presentation/pantry_staff_view.dart';
import 'package:nourishu_ai/features/settings/presentation/settings_view.dart';
import 'package:nourishu_ai/features/splash/splash_view.dart';
import 'package:nourishu_ai/main.dart';
import 'package:nourishu_ai/utils/local_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MoreOptionsView extends StatelessWidget {
  const MoreOptionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          // Profile Container
          BlocBuilder<UserSessionCubit, UserSessionModel?>(
            builder: (context, state) {
              return state == null
                  ? SizedBox.shrink()
                  : Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.fullname,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(state.university),
                            Text(
                              state.email,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),

                            SizedBox(height: 8),
                            state.isStaff || state.isAdmin
                                ? Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withAlpha(100),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          color: Colors.lightGreen,
                                          size: 14,
                                        ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            "You are a staff member",
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : SizedBox.shrink(),
                            state.isAdmin
                                ? Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    margin: EdgeInsets.only(top: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.yellow.withAlpha(100),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          color: Colors.yellow,
                                          size: 14,
                                        ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            "You are a Admin member",
                                            style: TextStyle(fontSize: 12),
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
          BlocBuilder<UserSessionCubit, UserSessionModel?>(
            builder: (context, state) {
              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        "Account Informations",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).primaryColor.withAlpha(50),
                        child: HeroIcon(HeroIcons.user),
                      ),
                      title: Text("Edit Profile"),
                      subtitle: Text("Edit your profile information"),
                      trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => OnboardingMainPanel(
                              model: OnboardingModel(
                                allergies: state!.allergies,
                                cookingSkills: state.cookingSkills,
                                dietPreferences: state.dietPreferences,
                                dob: state.dob,
                                excludes: state.excludes,
                                gender: state.gender,
                                goals: state.goals,
                                height: state.height,
                                includes: state.includes,
                                targetWeight: state.targetWeight,
                                university: state.university,
                                weight: state.weight,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).primaryColor.withAlpha(50),
                        child: HeroIcon(HeroIcons.lockClosed),
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, ChangePassword.path);
                      },
                      title: Text("Change Password"),
                      subtitle: Text("Change your password"),
                      trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                    ),
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).primaryColor.withAlpha(50),
                        child: HeroIcon(HeroIcons.arrowPath),
                      ),
                      title: Text("Recipe History"),
                      subtitle: Text("View your recipe history to try again"),
                      trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RecipeHistoryBlocPage(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).primaryColor.withAlpha(50),
                        child: HeroIcon(HeroIcons.heart),
                      ),
                      title: Text("Favourite Recipes"),
                      subtitle: Text("View your liked recipes and enjoy again"),
                      trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RecipeHistoryBlocPage(),
                          ),
                        );
                      },
                    ),

                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).primaryColor.withAlpha(50),
                        child: HeroIcon(HeroIcons.chartBarSquare),
                      ),
                      title: Text("Nutrients Intakes"),
                      subtitle: Text("Track your nutrients intakes"),
                      trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      onTap: () {
                        final repo = SupabaseNutrientsIntakeRepository(
                          Supabase.instance.client,
                        );

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NutrientsIntakePage(
                              repository: repo,
                              userId: supabase.auth.currentUser!.id,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "App Configurations",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).primaryColor.withAlpha(50),
                    child: HeroIcon(HeroIcons.cog6Tooth),
                  ),
                  title: Text("Settings"),
                  subtitle: Text("Change your settings"),
                  trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  onTap: () {
                    Navigator.pushNamed(context, SettingsView.routeName);
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).primaryColor.withAlpha(50),
                    child: HeroIcon(HeroIcons.clipboardDocument),
                  ),
                  title: Text("Privacy and policy"),
                  subtitle: Text("We recommend everyone to read it!"),
                  trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                  dense: true,
                  visualDensity: VisualDensity.compact,
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).primaryColor.withAlpha(50),
                    child: HeroIcon(HeroIcons.documentText),
                  ),
                  title: Text("Terms and Conditions"),
                  subtitle: Text("We recommend everyone to read it!"),
                  trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
                  dense: true,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),

          BlocBuilder<UserSessionCubit, UserSessionModel?>(
            builder: (context, state) {
              return state == null
                  ? SizedBox.shrink()
                  : (state.isStaff || state.isAdmin)
                  ? Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              "Staff/Admin access",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),

                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(
                                context,
                              ).primaryColor.withAlpha(50),
                              child: HeroIcon(HeroIcons.shoppingCart),
                            ),
                            title: Text("Pantry Inventory"),
                            subtitle: Text("Manage the pantry inventory"),
                            trailing: HeroIcon(
                              HeroIcons.chevronRight,
                              size: 16,
                            ),
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            onTap: () {
                              if (state.isStaff || state.isAdmin) {
                                Navigator.of(
                                  context,
                                ).pushNamed(PantryStaffView.routeName);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "This feature is only for staff members.",
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                          state.isAdmin
                              ? ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).primaryColor.withAlpha(50),
                                    child: HeroIcon(HeroIcons.userGroup),
                                  ),
                                  title: Text("Manage Staff"),
                                  subtitle: Text("Manage staff members"),
                                  trailing: HeroIcon(
                                    HeroIcons.chevronRight,
                                    size: 16,
                                  ),
                                  dense: true,
                                  visualDensity: VisualDensity.compact,
                                )
                              : SizedBox.shrink(),
                          state.isAdmin
                              ? ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).primaryColor.withAlpha(50),
                                    child: HeroIcon(HeroIcons.userPlus),
                                  ),
                                  title: Text("Manage Users"),
                                  subtitle: Text("View, Delete, Block users"),
                                  trailing: HeroIcon(
                                    HeroIcons.chevronRight,
                                    size: 16,
                                  ),
                                  dense: true,
                                  visualDensity: VisualDensity.compact,
                                )
                              : SizedBox.shrink(),
                        ],
                      ),
                    )
                  : SizedBox.shrink();
            },
          ),

          Card(
            child: ListTile(
              title: Text("Log Out"),
              leading: CircleAvatar(
                backgroundColor: Colors.red.shade100,
                child: HeroIcon(HeroIcons.arrowRightStartOnRectangle),
              ),
              subtitle: Text("Log out from the app"),
              trailing: HeroIcon(HeroIcons.chevronRight, size: 16),
              dense: true,
              visualDensity: VisualDensity.compact,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Text("Alert"),
                      content: Text("Do you want to logout"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text("No"),
                        ),
                        TextButton(
                          onPressed: () {
                            supabase.auth.signOut();
                            LocalAppStorage().clearTokens();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("You have been logged out"),
                              ),
                            );
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              SplashView.routeName,
                              (back) => false,
                            );
                          },
                          child: Text("Yes"),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
