import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

enum IncidentSeverity { critical, high, medium, low }

class Incident {
  final String id;
  final String title;
  final String description;
  final String timeAgo;
  final String status;
  final IncidentSeverity severity;

  const Incident({
    required this.id,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.status,
    required this.severity
  }); 
}