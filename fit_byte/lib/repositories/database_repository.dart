import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import '../models/meal_model.dart';
import '../models/workout_model.dart';
import '../services/database_service.dart';
import 'package:flutter/material.dart';

class DatabaseRepository {
  final DatabaseService _dbService = DatabaseService.instance;

  // --- User Profile DAO ---
  Future<void> saveUser(UserModel user) async {
    final db = await _dbService.database;
    await db.insert(
      'user_profile',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserModel?> getUser() async {
    final db = await _dbService.database;
    final maps = await db.query('user_profile');
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  // --- Calorie Logs DAO ---
  Future<void> insertMeal(Meal meal) async {
    final db = await _dbService.database;
    await db.insert('calorie_logs', {
      'title': meal.title,
      'subtitle': meal.subtitle,
      'calories': meal.calories,
      'icon': meal.icon.codePoint.toString(),
      'date': meal.time.toIso8601String(),
    });
  }

  Future<List<Meal>> getMeals() async {
    final db = await _dbService.database;
    final result = await db.query('calorie_logs', orderBy: 'date DESC');
    return result.map((json) => Meal(
      id: json['id'].toString(),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      calories: json['calories'] as int,
      icon: IconData(int.parse(json['icon'] as String), fontFamily: 'MaterialIcons'),
      time: DateTime.parse(json['date'] as String),
    )).toList();
  }

  Future<void> deleteMeal(String id) async {
    final db = await _dbService.database;
    await db.delete('calorie_logs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Workout DAO ---
  Future<void> insertWorkout(Workout workout) async {
    final db = await _dbService.database;
    await db.insert('workouts', workout.toMap());
  }

  Future<List<Workout>> getWorkouts() async {
    final db = await _dbService.database;
    final result = await db.query('workouts', orderBy: 'date DESC');
    return result.map((json) => Workout.fromMap(json)).toList();
  }
}
