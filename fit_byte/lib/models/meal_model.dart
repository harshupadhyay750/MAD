import 'package:flutter/material.dart';

class Meal {
  final String id;
  final String title;
  final String subtitle;
  final int calories;
  final IconData icon;
  final DateTime time;

  Meal({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.calories,
    required this.icon,
    required this.time,
  });
}
