import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/providers.dart';
import '../../models/meal_model.dart';
import 'package:intl/intl.dart';

import '../settings/profile_view.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meals = ref.watch(mealsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileView()));
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          // Simulate refresh
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCalorieCard(context, ref),
              const SizedBox(height: 24),
              const Text(
                'Macros',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildMacroRow(ref),
              const SizedBox(height: 24),
              _buildWaterIntakeCard(context, ref),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Today\'s Meals',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => _showAddMealDialog(context, ref),
                    child: const Text('Add Meal'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildMealList(meals, ref),
              const SizedBox(height: 80), // Space for FAB
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMealDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Log Meal'),
      ),
    );
  }

  Widget _buildCalorieCard(BuildContext context, WidgetRef ref) {
    final caloriesEaten = ref.watch(caloriesEatenProvider);
    final caloriesGoal = ref.watch(caloriesGoalProvider);
    final remaining = caloriesGoal - caloriesEaten;
    final percent = (caloriesEaten / caloriesGoal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Remaining',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              Text(
                remaining.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildCalorieMiniInfo('Eaten', caloriesEaten.toString()),
                  const SizedBox(width: 24),
                  _buildCalorieMiniInfo('Goal', caloriesGoal.toString()),
                ],
              ),
            ],
          ),
          CircularPercentIndicator(
            radius: 55.0,
            lineWidth: 10.0,
            percent: percent,
            animation: true,
            animateFromLastPercent: true,
            center: Text(
              "${(percent * 100).toInt()}%",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            progressColor: Colors.white,
            backgroundColor: Colors.white24,
            circularStrokeCap: CircularStrokeCap.round,
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieMiniInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildMacroRow(WidgetRef ref) {
    final protein = ref.watch(proteinEatenProvider);
    final carbs = ref.watch(carbsEatenProvider);
    final fat = ref.watch(fatEatenProvider);

    final pGoal = ref.watch(proteinGoalProvider);
    final cGoal = ref.watch(carbsGoalProvider);
    final fGoal = ref.watch(fatGoalProvider);

    return Row(
      children: [
        Expanded(child: _buildMacroItem('Protein', '${protein.toInt()}/${pGoal.toInt()}g', (protein / pGoal).clamp(0.0, 1.0), Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _buildMacroItem('Carbs', '${carbs.toInt()}/${cGoal.toInt()}g', (carbs / cGoal).clamp(0.0, 1.0), Colors.orange)),
        const SizedBox(width: 12),
        Expanded(child: _buildMacroItem('Fat', '${fat.toInt()}/${fGoal.toInt()}g', (fat / fGoal).clamp(0.0, 1.0), Colors.red)),
      ],
    );
  }

  Widget _buildMacroItem(String label, String value, double percent, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          LinearPercentIndicator(
            padding: EdgeInsets.zero,
            lineHeight: 6.0,
            percent: percent,
            progressColor: color,
            backgroundColor: color.withValues(alpha: 0.1),
            barRadius: const Radius.circular(3),
            animation: true,
            animateFromLastPercent: true,
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildWaterIntakeCard(BuildContext context, WidgetRef ref) {
    final waterIntake = ref.watch(waterIntakeProvider);
    final waterGoal = ref.watch(dailyWaterGoalProvider);
    final percent = (waterIntake / waterGoal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.water_drop, color: Colors.blue, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Water Intake',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  '$waterIntake / $waterGoal ml',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                LinearPercentIndicator(
                  padding: EdgeInsets.zero,
                  lineHeight: 8.0,
                  percent: percent,
                  progressColor: Colors.blue,
                  backgroundColor: Colors.blue.withValues(alpha: 0.1),
                  barRadius: const Radius.circular(4),
                  animation: true,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.blue, size: 32),
            onPressed: () {
              ref.read(waterIntakeProvider.notifier).state += 250;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMealList(List<Meal> meals, WidgetRef ref) {
    if (meals.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text('No meals logged today', style: TextStyle(color: Colors.grey)),
        ),
      );
    }
    return Column(
      children: meals.map((meal) => _buildMealItem(meal, ref)).toList(),
    );
  }

  Widget _buildMealItem(Meal meal, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange.withValues(alpha: 0.1),
          child: Icon(meal.icon, color: Colors.orange),
        ),
        title: Text(meal.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${meal.subtitle} • ${DateFormat('HH:mm').format(meal.time)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${meal.calories} kcal',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
              onPressed: () {
                ref.read(mealsProvider.notifier).deleteMeal(meal.id);
              },
            ),

          ],
        ),
      ),
    );
  }

  void _showAddMealDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final caloriesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Meal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Meal Name (e.g. Snack)'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: caloriesController,
              decoration: const InputDecoration(labelText: 'Calories'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text;
              final calories = int.tryParse(caloriesController.text) ?? 0;
              if (title.isNotEmpty && calories > 0) {
                final newMeal = Meal(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: title,
                  subtitle: 'Manual Entry',
                  calories: calories,
                  icon: Icons.restaurant,
                  time: DateTime.now(),
                );
                ref.read(mealsProvider.notifier).addMeal(newMeal);
                
                Navigator.pop(context);
              }
            },

            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
