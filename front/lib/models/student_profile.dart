import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class StudentProfile {
  final String name;
  final int easyCompletedTasks;
  final int mediumCompletedTasks;
  final int hardCompletedTasks;
  final int scorePercent;

  const StudentProfile({
    required this.name,
    required this.easyCompletedTasks,
    required this.mediumCompletedTasks,
    required this.hardCompletedTasks,
    required this.scorePercent,
  });

  int get totalCompleted =>
      easyCompletedTasks + mediumCompletedTasks + hardCompletedTasks;

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'ИС';
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: json['name'] ?? 'Студент ИБ',
      easyCompletedTasks: (json['easy_completed_tasks'] as num?)?.toInt() ?? 0,
      mediumCompletedTasks:
          (json['medium_completed_tasks'] as num?)?.toInt() ?? 0,
      hardCompletedTasks: (json['hard_completed_tasks'] as num?)?.toInt() ?? 0,
      scorePercent: (json['score_percent'] as num?)?.toInt() ?? 0,
    );
  }

  static Future<StudentProfile> loadFromDisk() async {
    try {
      final file = File('data/data.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final Map<String, dynamic> jsonMap = json.decode(content);
        return StudentProfile.fromJson(jsonMap);
      }
    } catch (e) {
      debugPrint('Ошибка чтения data/data.json: $e');
    }

    return const StudentProfile(
      name: 'Иван Смирнов',
      easyCompletedTasks: 0,
      mediumCompletedTasks: 0,
      hardCompletedTasks: 0,
      scorePercent: 0,
    );
  }
}
