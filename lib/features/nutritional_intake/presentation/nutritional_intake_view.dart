import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_bloc.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_event.dart';
import 'package:nourishu_ai/features/nutritional_intake/bloc/intake_state.dart';
import 'package:nourishu_ai/features/nutritional_intake/models/nutritional_intake_model.dart';
import 'package:nourishu_ai/features/nutritional_intake/repository/nutritional_repo.dart';
import 'dart:math' as math;

class NutrientsIntakePage extends StatelessWidget {
  static const routeName = '/nutrientsIntake';
  final NutrientsIntakeRepository repository;
  final String userId;
  const NutrientsIntakePage({
    super.key,
    required this.repository,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NutrientsIntakeBloc(repository)..add(LoadLastWeek(userId)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Nutrients Intake'),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Builder(
              builder: (context) {
                return _ActionBar(
                  onToday: () => context.read<NutrientsIntakeBloc>().add(
                    LoadToday(userId),
                  ),
                  onPickRange: () async {
                    final now = DateTime.now();
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(now.year - 2),
                      lastDate: DateTime(now.year + 1),
                      helpText: 'Select intake range',
                    );
                    if (picked != null) {
                      final from = DateTime.utc(
                        picked.start.year,
                        picked.start.month,
                        picked.start.day,
                      );
                      final to = DateTime.utc(
                        picked.end.year,
                        picked.end.month,
                        picked.end.day,
                        23,
                        59,
                        59,
                      );
                      // ignore: use_build_context_synchronously
                      context.read<NutrientsIntakeBloc>().add(
                        LoadRange(userId: userId, fromUtc: from, toUtc: to),
                      );
                    }
                  },
                );
              },
            ),
            Expanded(
              child: BlocBuilder<NutrientsIntakeBloc, IntakeState>(
                builder: (context, state) {
                  if (state is IntakeLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is IntakeError) {
                    return _ErrorView(
                      message: state.message,
                      onRetry: () => context.read<NutrientsIntakeBloc>().add(
                        LoadLastWeek(userId),
                      ),
                    );
                  } else if (state is IntakeLoaded) {
                    return _Content(state: state);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final VoidCallback onToday;
  final VoidCallback onPickRange;
  const _ActionBar({required this.onToday, required this.onPickRange});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          FilledButton.icon(
            onPressed: onToday,
            icon: const Icon(Icons.today_rounded),
            label: const Text("Today's Intakes"),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onPickRange,
            icon: const Icon(Icons.date_range_rounded),
            label: const Text('Pick Range'),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final IntakeLoaded state;
  const _Content({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rangeText = '${_fmt(state.fromUtc)} — ${_fmt(state.toUtc)}';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          rangeText,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'Calories Over Time',
          child: _CaloriesChart(days: state.days),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'Carbs Over Time (g)',
          child: _CarbsChart(days: state.days),
        ),
        const SizedBox(height: 12),
        _Card(
          title: 'Macros by Day (g)',
          child: _MacrosChart(days: state.days),
        ),
        const SizedBox(height: 16),
        _Card(
          title: 'Items Consumed',
          child: _ItemsList(items: state.items),
        ),
      ],
    );
  }

  String _fmt(DateTime utc) {
    final d = utc.toLocal();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _CaloriesChart extends StatelessWidget {
  final List<DailyPoint> days;
  const _CaloriesChart({required this.days});

  @override
  Widget build(BuildContext context) {
    final spots = List.generate(
      days.length,
      (i) => FlSpot(i.toDouble(), days[i].calories),
    );
    final maxCalories = days.map((e) => e.calories).fold<double>(0, math.max);
    final maxY = math.max(100.0, maxCalories * 1.25);
    final cleanedMaxY = double.parse(maxY.toStringAsFixed(0));

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: cleanedMaxY,
          // --- UI Enhancements for Modern Look ---
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: Color(0xFFE0E0E0), // Light grey for grid
                strokeWidth: 0.5,
                dashArray: [5, 5],
              );
            },
          ),
          borderData: FlBorderData(
            show: false,
          ), // Border is removed for minimalism
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final text = '${spot.y.toStringAsFixed(0)} Cal';
                  return LineTooltipItem(
                    text,
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          // --- Axis Titles ---
          titlesData: FlTitlesData(
            show: true,
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(0),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
          // --- Line Bar Data with Gradient ---
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              color: Theme.of(context).primaryColor,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor.withOpacity(0.3),
                    Theme.of(context).primaryColor.withOpacity(0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacrosChart extends StatelessWidget {
  final List<DailyPoint> days;
  const _MacrosChart({required this.days});
  @override
  Widget build(BuildContext context) {
    final groups = <BarChartGroupData>[];
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: (d.protein + d.carbs + d.fat),
              rodStackItems: [
                BarChartRodStackItem(
                  0,
                  d.protein,
                  Theme.of(context).colorScheme.primary,
                ),
                BarChartRodStackItem(
                  d.protein,
                  d.protein + d.carbs,
                  Theme.of(context).colorScheme.secondary,
                ),
                BarChartRodStackItem(
                  d.protein + d.carbs,
                  d.protein + d.carbs + d.fat,
                  Theme.of(context).colorScheme.tertiary,
                ),
              ],
              width: 18,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          barGroups: groups,
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: (days.length / 6).clamp(1, double.infinity),
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= days.length) return const SizedBox.shrink();
                  final d = days[i].day;
                  return Text(
                    '${d.month}/${d.day}',
                    style: Theme.of(context).textTheme.labelSmall,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CarbsChart extends StatelessWidget {
  final List<DailyPoint> days;
  const _CarbsChart({required this.days});

  @override
  Widget build(BuildContext context) {
    final spots = List.generate(
      days.length,
      (i) => FlSpot(i.toDouble(), days[i].carbs),
    );
    final maxCarbs = days.map((e) => e.carbs).fold<double>(0, math.max);
    final maxY = math.max(20.0, maxCarbs * 1.25);
    final cleanedMaxY = double.parse(maxY.toStringAsFixed(0));

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: cleanedMaxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: Color(0xFFE0E0E0),
                strokeWidth: 0.5,
                dashArray: [5, 5],
              );
            },
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final text = '${spot.y.toStringAsFixed(0)}g Carbs';
                  return LineTooltipItem(
                    text,
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(0),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              color: const Color(0xFF2196F3), // Main line color (Blue)
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF2196F3).withOpacity(0.3),
                    const Color(0xFF2196F3).withOpacity(0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemsList extends StatelessWidget {
  final List<NutrientIntakeRow> items;
  const _ItemsList({required this.items});
  @override
  Widget build(BuildContext context) {
    final sorted = [...items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final it = sorted[i];
        return ListTile(
          leading: CircleAvatar(
            child: Text(
              it.dishName.isNotEmpty ? it.dishName[0].toUpperCase() : '?',
            ),
          ),
          title: Text(it.dishName),
          subtitle: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _chip(
                context,
                Icons.local_fire_department_outlined,
                '${it.calories.toStringAsFixed(0)} kcal',
              ),
              _chip(
                context,
                Icons.fitness_center,
                '${it.protein.toStringAsFixed(0)} g P',
              ),
              _chip(
                context,
                Icons.bakery_dining,
                '${it.carbs.toStringAsFixed(0)} g C',
              ),
              _chip(
                context,
                Icons.water_drop_outlined,
                '${it.fat.toStringAsFixed(0)} g F',
              ),
            ],
          ),
          trailing: Text(_fmtDate(it.createdAt.toLocal())),
        );
      },
    );
  }

  Widget _chip(BuildContext context, IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 14), const SizedBox(width: 4), Text(text)],
    ),
  );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 8),
            Text(
              'Could not load intake',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

String _fmtDate(DateTime dt) =>
    '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
