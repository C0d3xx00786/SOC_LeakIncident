import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../models/incident.dart';

class IncidentCard extends StatelessWidget {
  final Incident incident;
  final VoidCallback onActionTap;

  const IncidentCard({
    super.key,
    required this.incident,
    required this.onActionTap,
  });

  Color _getServityColor() {
    switch (incident.severity) {
      case IncidentSeverity.critical:
        return AppColors.critical;
      case IncidentSeverity.high:
        return AppColors.high;
      case IncidentSeverity.medium:
        return AppColors.medium;
      case IncidentSeverity.low:
        return AppColors.low;
    }
  }

  @override
  Widget build(BuildContext context) {
    final servityColor = _getServityColor();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: servityColor, width: 4),
          top: const BorderSide(color: AppColors.border, width: 1),
          right: const BorderSide(color: AppColors.border, width: 1),
          bottom: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TODO: добавить шапку карточки, заголовок, описание и кнопку
          Text(incident.title),
        ],
      ),
    );
  }
}