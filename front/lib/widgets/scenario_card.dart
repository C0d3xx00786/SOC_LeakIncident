import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../models/scenario.dart';

class ScenarioCard extends StatelessWidget {
  final Scenario scenario;
  final VoidCallback onStartTap;

  const ScenarioCard({
    super.key,
    required this.scenario,
    required this.onStartTap
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border)
      ),
    );
  }
}