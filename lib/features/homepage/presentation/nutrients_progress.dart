import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nourishu_ai/features/homepage/cubit/nutrients_intake_cubit.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_bloc.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_event.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_state.dart';
import 'package:nourishu_ai/features/nutritional_intake/models/nutritional_intake_model.dart';
import 'package:nourishu_ai/features/nutritional_intake/repository/nutritional_repo.dart';
import 'package:nourishu_ai/main.dart';

class NutrientsProgress extends StatelessWidget {
  NutrientsProgress({super.key});

  // You can pull these from user preferences later
  static const double _goalCalories = 2000;
  static const double _goalProteinG = 150;
  static const double _goalCarbsG = 250;
  static const double _goalFatG = 70;

  String _formatRangeLabel(DateTime start, DateTime end) {
    final f = DateFormat('MMM d, y');
    if (start.year == end.year &&
        start.month == end.month &&
        start.day == end.day) {
      return f.format(start);
    }
    return '${f.format(start)} – ${f.format(end)}';
  }

  double _safeProgress(double value, double goal) {
    if (goal <= 0) return 0;
    final p = value / goal;
    return p.isFinite ? p.clamp(0, 1) : 0;
  }

  SupabaseNutrientsIntakeRepository repository =
      SupabaseNutrientsIntakeRepository(supabase);
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // The grid shows totals based on the latest MealLoadSuccess (or zeros)
        BlocProvider(
          create: (context) =>
              NutrientsIntakeBloc(repository)
                ..add(LoadLastWeek(supabase.auth.currentUser!.id)),
          child: BlocBuilder<NutrientsIntakeBloc, IntakeState>(
            builder: (context, state) {
              return state is IntakeLoading
                  ? CircularProgressIndicator()
                  : state is IntakeError
                  ? Text(state.message)
                  : state is IntakeLoaded
                  ? Builder(
                      builder: (context) {
                        double calories = state.items.fold(
                          0,
                          (sum, item) => sum + item.calories,
                        );
                        double protein = state.items.fold(
                          0,
                          (sum, item) => sum + item.protein,
                        );
                        ;
                        double carbs = state.items.fold(
                          0,
                          (sum, item) => sum + item.carbs,
                        );
                        double fat = state.items.fold(
                          0,
                          (sum, item) => sum + item.fat,
                        );

                        final tiles = [
                          ProgressTile(
                            title: 'Calories',
                            icon: Icons.local_fire_department_outlined,
                            currentValue: calories,
                            targetValue: _goalCalories,
                            unit: 'kcal',
                            color: Colors.orange,
                          ),
                          ProgressTile(
                            title: 'Fats',
                            icon: Icons.fastfood_outlined,
                            currentValue: fat,
                            targetValue: _goalFatG,

                            unit: 'g',
                            color: Colors.red,
                          ),
                          ProgressTile(
                            title: 'Carbs',
                            icon: Icons.rice_bowl_outlined,
                            currentValue: carbs,
                            targetValue: _goalCarbsG,
                            unit: 'g',
                            color: Colors.blue,
                          ),
                          ProgressTile(
                            title: 'Protein',
                            icon: Icons.fitness_center,
                            currentValue: protein,
                            targetValue: _goalProteinG,
                            unit: 'g',
                            color: Colors.purple,
                          ),
                        ];
                        return Column(
                          children: [
                            GridView.count(
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              crossAxisCount: 1,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 4,
                              children: tiles,
                            ),
                            ListView.separated(
                              shrinkWrap: true,
                              itemCount: state.items.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, i) {
                                final day = state.items[i].createdAt;
                                final t = state.items[i];
                                return ListTile(
                                  dense: true,
                                  title: Text(state.items[i].dishName),
                                  subtitle: Text(
                                    'Calories ${t.calories.toStringAsFixed(0)}, '
                                    'P ${t.protein.toStringAsFixed(1)}g · '
                                    'C ${t.carbs.toStringAsFixed(1)}g · '
                                    'F ${t.fat.toStringAsFixed(1)}g',
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    )
                  : const Text('No data');

              // return Container(
              //   child: GridView.count(
              //     physics: NeverScrollableScrollPhysics(),
              //     shrinkWrap: true,
              //     crossAxisCount: 2,
              //     crossAxisSpacing: 16,
              //     mainAxisSpacing: 16,
              //     childAspectRatio: 1.0,

              //     children: tiles,
              //   ),
              // );
            },
          ),
        ),
      ],
    );
  }
}

class ProgressTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final double currentValue;
  final double targetValue;
  final Color color;
  final String unit;

  const ProgressTile({
    Key? key,
    required this.title,
    required this.icon,
    required this.currentValue,
    required this.targetValue,
    required this.color,
    this.unit = '',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Calculate progress ratio (0.0 to 1.0) and percentage
    final progress = targetValue > 0
        ? (currentValue / targetValue).clamp(0.0, 1.0)
        : 0.0;
    final percentage = (progress * 100).toStringAsFixed(0);

    // Format the current and target values
    final formattedCurrentValue = currentValue.toStringAsFixed(
      currentValue.truncateToDouble() == currentValue ? 0 : 1,
    );
    final formattedTargetValue = targetValue.toStringAsFixed(
      targetValue.truncateToDouble() == targetValue ? 0 : 1,
    );

    // Determine the border thickness based on progress (subtle visual indicator)
    final progressThickness = 2.0 + (progress * 4.0).clamp(2.0, 6.0);

    // Determine color shade for visual feedback on goal status
    final displayColor = progress >= 1.0 ? Colors.green.shade600 : color;

    return Container(
      // The main card container
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        // Use a prominent side-border for a unique visual cue
        border: Border(
          left: BorderSide(color: displayColor, width: progressThickness),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Icon and Title/Subtitle
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title Row (Icon + Title)
              Row(
                children: [
                  Icon(icon, color: displayColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Subtitle (Target and Percentage)
              Text(
                'Target: $formattedTargetValue $unit\n(${percentage}% done)',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),

          const Spacer(),

          // // 2. Highlighted Value (Right Side)
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          //   decoration: BoxDecoration(
          //     color: displayColor.withOpacity(0.1),
          //     borderRadius: BorderRadius.circular(8),
          //   ),
          //   child: Text(
          //     '$formattedCurrentValue $unit',
          //     style: Theme.of(context).textTheme.titleLarge!.copyWith(
          //       fontWeight: FontWeight.w900,
          //       color: displayColor,
          //       // Subtle size reduction for smaller screens
          //       fontSize: 20,
          //     ),
          //   ),
          // ),
          Container(
            height: 90,
            width: 90,
            child: Stack(
              children: [
                Center(
                  child: SizedBox(
                    height: 90,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6, // Thicker stroke
                        backgroundColor: color.withOpacity(
                          0.2,
                        ), // Lighter background for progress
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        strokeCap:
                            StrokeCap.round, // Rounded ends for modern look
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,

                    children: [
                      Text(
                        formattedCurrentValue,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (unit.isNotEmpty)
                        Text(
                          unit,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
