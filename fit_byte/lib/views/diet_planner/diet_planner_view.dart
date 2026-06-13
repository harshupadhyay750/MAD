import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../ai_chat/ai_chat_view.dart';

class DietPlannerView extends ConsumerWidget {
  const DietPlannerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final goals = ref.watch(nutritionGoalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Diet Planner'),
      ),
      body: user == null
          ? const Center(child: Text('Please complete your profile to see your plan.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileSummary(user, goals),
                  const SizedBox(height: 24),
                  const Text(
                    'Recommended Strategy',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildStrategyCard(context, user, goals),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'AI Generated Daily Plan',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.blue),
                        onPressed: () => _navigateToAIChat(context, user),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDailyMeals(user),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _navigateToAIChat(context, user),
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generate Custom AI Plan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _navigateToAIChat(BuildContext context, user) {
    final prompt = 'Generate a detailed daily diet plan for a ${user.age} year old ${user.gender} weighing ${user.weight}kg with a goal weight of ${user.goalWeight}kg. Activity level is ${user.activityLevel} and dietary preference is ${user.dietaryPreference}.';
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AIChatView(initialMessage: prompt)),
    );
  }

  Widget _buildProfileSummary(user, goals) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniStat('Goal', '${user.goalWeight}kg'),
              _buildMiniStat('Target', '${goals['calories']} kcal'),
              _buildMiniStat('Type', user.dietaryPreference),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStrategyCard(BuildContext context, user, goals) {
    String strategy = user.goalWeight < user.weight ? 'Weight Loss' : 'Muscle Gain';
    if (user.goalWeight == user.weight) strategy = 'Maintenance';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.blue.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strategy, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 8),
            Text('To reach ${user.goalWeight}kg, you need a daily intake of ${goals['calories']} kcal with a focus on ${user.dietaryPreference} foods.'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMacroTag('P: ${goals['protein']}g', Colors.blue),
                _buildMacroTag('C: ${goals['carbs']}g', Colors.orange),
                _buildMacroTag('F: ${goals['fat']}g', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _buildDailyMeals(user) {
    return Column(
      children: [
        _buildMealItem('Breakfast', _getMeal('Breakfast', user.dietaryPreference), '350 kcal'),
        _buildMealItem('Lunch', _getMeal('Lunch', user.dietaryPreference), '600 kcal'),
        _buildMealItem('Dinner', _getMeal('Dinner', user.dietaryPreference), '500 kcal'),
        _buildMealItem('Snack', 'Seasonal Fruits or Nuts', '150 kcal'),
      ],
    );
  }

  String _getMeal(String type, String pref) {
    if (pref == 'Vegetarian') {
      if (type == 'Breakfast') return 'Panner Sandwich & Juice';
      if (type == 'Lunch') return 'Brown Rice & Dal Tadka';
      return 'Mixed Veg Curry & Roti';
    }
    if (pref == 'Keto') {
      if (type == 'Breakfast') return 'Avocado & Scrambled Eggs';
      if (type == 'Lunch') return 'Grilled Chicken Salad';
      return 'Salmon with Asparagus';
    }
    return 'Oatmeal & Fruits';
  }

  Widget _buildMealItem(String title, String meal, String cals) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.restaurant, color: Colors.blue),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(meal),
      trailing: Text(cals, style: const TextStyle(color: Colors.grey, fontSize: 12)),
    );
  }
}
