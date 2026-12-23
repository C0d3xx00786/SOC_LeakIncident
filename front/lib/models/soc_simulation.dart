import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

class SocSimulation {
  final String simulationNumber;
  final String title;
  final String difficulty;
  final String circumstances;
  final List<DigitalEvidence> digitalEvidence;
  final List<Interviewee> interviewees;
  final MitreTask task1;
  final ReportTask task2;

  const SocSimulation({
    required this.simulationNumber,
    required this.title,
    required this.difficulty,
    required this.circumstances,
    required this.digitalEvidence,
    required this.interviewees,
    required this.task1,
    required this.task2,
  });

  static Future<SocSimulation> loadFromAsset(String path) async {
    String jsonString;
    final file = File(path);
    if (await file.exists()) {
      jsonString = await file.readAsString();
    } else {
      jsonString = await rootBundle.loadString(path);
    }
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    return SocSimulation.fromJson(jsonMap);
  }

  factory SocSimulation.fromJson(Map<String, dynamic> json) {
    return SocSimulation(
      simulationNumber: json['simulation_number'] ?? '',
      title: json['title'] ?? '',
      difficulty: json['difficulty'] ?? '',
      circumstances: json['circumstances'] ?? '',
      digitalEvidence: (json['digital_evidence'] as List<dynamic>? ?? [])
          .map((e) => DigitalEvidence.fromJson(e))
          .toList(),
      interviewees: (json['interviewees'] as List<dynamic>? ?? [])
          .map((e) => Interviewee.fromJson(e))
          .toList(),
      task1: MitreTask.fromJson(json['task_1'] ?? {}),
      task2: ReportTask.fromJson(json['task_2'] ?? {}),
    );
  }
}

class DigitalEvidence {
  final String name;
  final bool
  isTable; // true для MAIL_REVIEW / BROWSER_SOURCE, false для сырых логов
  final List<Map<String, String>> tableRows;
  final List<String> logLines;

  const DigitalEvidence({
    required this.name,
    required this.isTable,
    required this.tableRows,
    required this.logLines,
  });

  factory DigitalEvidence.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] as List<dynamic>? ?? [];
    final bool isTable = rawData.isNotEmpty && rawData.first is Map;

    if (isTable) {
      final rows = rawData.map((item) {
        final map = item as Map<String, dynamic>;
        return map.map((key, value) => MapEntry(key, value.toString()));
      }).toList();

      return DigitalEvidence(
        name: json['name'] ?? '',
        isTable: true,
        tableRows: rows,
        logLines: const [],
      );
    } else {
      return DigitalEvidence(
        name: json['name'] ?? '',
        isTable: false,
        tableRows: const [],
        logLines: rawData.map((e) => e.toString()).toList(),
      );
    }
  }
}

class Interviewee {
  final String name;
  final String position;
  final List<String> interviewResults;

  const Interviewee({
    required this.name,
    required this.position,
    required this.interviewResults,
  });

  factory Interviewee.fromJson(Map<String, dynamic> json) {
    return Interviewee(
      name: json['name'] ?? '',
      position: json['position'] ?? '',
      interviewResults: (json['interview_results'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class MitreRow {
  final String letter;
  final String technique;
  final String tactic;
  final String attackerAction;

  const MitreRow({
    required this.letter,
    required this.technique,
    required this.tactic,
    required this.attackerAction,
  });

  factory MitreRow.fromJson(Map<String, dynamic> json) {
    return MitreRow(
      letter: json['letter'] ?? '',
      technique: json['technique'] ?? '',
      tactic: json['tactic'] ?? '',
      attackerAction: json['attacker_action'] ?? '',
    );
  }
}

class MitreTask {
  final List<MitreRow> mixedRows;
  final List<String> correctSequence;

  const MitreTask({required this.mixedRows, required this.correctSequence});

  factory MitreTask.fromJson(Map<String, dynamic> json) {
    return MitreTask(
      mixedRows: (json['mixed_rows'] as List<dynamic>? ?? [])
          .map((e) => MitreRow.fromJson(e))
          .toList(),
      correctSequence: (json['correct_sequence'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class ReportOption {
  final String letter;
  final String title;
  final String description;
  final List<String> solution;
  final bool isCorrect;

  const ReportOption({
    required this.letter,
    required this.title,
    required this.description,
    required this.solution,
    required this.isCorrect,
  });

  factory ReportOption.fromJson(Map<String, dynamic> json) {
    return ReportOption(
      letter: json['letter'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      solution: (json['solution'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      isCorrect: json['is_correct'] ?? false,
    );
  }
}

class ReportTask {
  final List<ReportOption> options;

  const ReportTask({required this.options});

  factory ReportTask.fromJson(Map<String, dynamic> json) {
    return ReportTask(
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => ReportOption.fromJson(e))
          .toList(),
    );
  }
}
