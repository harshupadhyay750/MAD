import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../services/ai_service.dart';
import '../models/meal_model.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';
import '../utils/nutrition_calculator.dart';
import '../repositories/database_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Database Repository Provider
final databaseRepositoryProvider = Provider<DatabaseRepository>((ref) {
  return DatabaseRepository();
});

// SharedPreferences Provider
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

// User Data Provider (Persistent with Database)
final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  final dbRepo = ref.watch(databaseRepositoryProvider);
  return UserNotifier(dbRepo);
});

class UserNotifier extends StateNotifier<UserModel?> {
  final DatabaseRepository _dbRepo;

  UserNotifier(this._dbRepo) : super(null) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    state = await _dbRepo.getUser();
  }

  Future<void> saveUser(UserModel user) async {
    state = user;
    await _dbRepo.saveUser(user);
  }

  Future<void> clearUser() async {
    state = null;
  }
}

final authRepositoryProvider = Provider<BaseAuthRepository>((ref) {
  try {
    Firebase.app();
    return AuthRepository();
  } catch (e) {
    return MockAuthRepository();
  }
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

final navigationProvider = StateProvider<int>((ref) => 0);

// Settings Providers
final themeModeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeNotifier(prefs);
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  final SharedPreferences _prefs;
  ThemeNotifier(this._prefs) : super(ThemeMode.system) {
    _loadTheme();
  }
  void _loadTheme() {
    final theme = _prefs.getString('theme_mode');
    if (theme == 'light') state = ThemeMode.light;
    if (theme == 'dark') state = ThemeMode.dark;
  }
  void toggleTheme(bool isDark) {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    _prefs.setString('theme_mode', isDark ? 'dark' : 'light');
  }
}

final languageProvider = StateProvider<String>((ref) => 'English');

final waterIntakeProvider = StateProvider<int>((ref) => 0);

final dailyWaterGoalProvider = StateProvider<int>((ref) => 2500);

// Calculated Goals Provider
final nutritionGoalsProvider = Provider<Map<String, int>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) {
    return {
      'calories': 2000,
      'protein': 150,
      'carbs': 200,
      'fat': 70,
    };
  }
  return NutritionCalculator.calculateDailyGoals(user);
});

final caloriesEatenProvider = StateProvider<int>((ref) {
  final meals = ref.watch(mealsProvider);
  return meals.fold(0, (sum, item) => sum + item.calories);
});

final caloriesGoalProvider = Provider<int>((ref) {
  return ref.watch(nutritionGoalsProvider)['calories'] ?? 2000;
});

// Macro Providers
final proteinEatenProvider = StateProvider<double>((ref) {
  final meals = ref.watch(mealsProvider);
  // Approximation for demo
  return meals.fold(0.0, (sum, item) => sum + (item.calories * 0.1) / 4);
});
final carbsEatenProvider = StateProvider<double>((ref) {
  final meals = ref.watch(mealsProvider);
  return meals.fold(0.0, (sum, item) => sum + (item.calories * 0.5) / 4);
});
final fatEatenProvider = StateProvider<double>((ref) {
  final meals = ref.watch(mealsProvider);
  return meals.fold(0.0, (sum, item) => sum + (item.calories * 0.4) / 9);
});

final proteinGoalProvider = Provider<double>((ref) {
  return (ref.watch(nutritionGoalsProvider)['protein'] ?? 150).toDouble();
});
final carbsGoalProvider = Provider<double>((ref) {
  return (ref.watch(nutritionGoalsProvider)['carbs'] ?? 200).toDouble();
});
final fatGoalProvider = Provider<double>((ref) {
  return (ref.watch(nutritionGoalsProvider)['fat'] ?? 70).toDouble();
});

// Meals Provider (Persistent with Database)
final mealsProvider = StateNotifierProvider<MealsNotifier, List<Meal>>((ref) {
  final dbRepo = ref.watch(databaseRepositoryProvider);
  return MealsNotifier(dbRepo);
});

class MealsNotifier extends StateNotifier<List<Meal>> {
  final DatabaseRepository _dbRepo;

  MealsNotifier(this._dbRepo) : super([]) {
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    state = await _dbRepo.getMeals();
  }

  Future<void> addMeal(Meal meal) async {
    await _dbRepo.insertMeal(meal);
    state = await _dbRepo.getMeals();
  }

  Future<void> deleteMeal(String id) async {
    await _dbRepo.deleteMeal(id);
    state = await _dbRepo.getMeals();
  }
}

// Workout Provider
final workoutProvider = StateNotifierProvider<WorkoutNotifier, List<Workout>>((ref) {
  final dbRepo = ref.watch(databaseRepositoryProvider);
  return WorkoutNotifier(dbRepo);
});

class WorkoutNotifier extends StateNotifier<List<Workout>> {
  final DatabaseRepository _dbRepo;
  WorkoutNotifier(this._dbRepo) : super([]) {
    _loadWorkouts();
  }
  Future<void> _loadWorkouts() async => state = await _dbRepo.getWorkouts();
  Future<void> addWorkout(Workout w) async {
    await _dbRepo.insertWorkout(w);
    _loadWorkouts();
  }
}
