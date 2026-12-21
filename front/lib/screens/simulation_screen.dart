import 'package:material_ui/material_ui.dart';

import '../models/soc_simulation.dart';
import '../theme/app_colors.dart';

class SimulationScreen extends StatefulWidget {
  final String assetPath;

  const SimulationScreen({super.key, required this.assetPath});

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  SocSimulation? _simulation;
  String? _error;

  int _currentPhase = 0; // 0 - Улики, 1 - Опрос, 2 - Задания
  int _selectedEvidenceIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final sim = await SocSimulation.loadFromAsset(widget.assetPath);
      setState(() {
        _simulation = sim;
      });
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки симуляции: $e';
      });
    }
  }

  void _showPhaseHelp() {
    const phaseDescriptions = [
      'Фаза 1 — Цель фазы: изучить технические свидетельства, установить временную последовательность событий и сформировать первоначальную версию инцидента.',
      'Фаза 2 — Цель фазы: получить показания участников, проверить первоначальные версии, сопоставить их с цифровыми доказательствами и установить обстоятельства компрометации.',
      'Фаза 3 — Цель фазы: на основании всех полученных материалов восстановить последовательность действий атакующего, сопоставить каждое действие с MITRE ATT&CK Enterprise и выбрать правильный вариант итогового отчёта SOC.',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: Row(
          children: [
            const Icon(Icons.help_outline, color: AppColors.accent),
            const SizedBox(width: 8),
            Text('Справка по Фазе ${_currentPhase + 1}'),
          ],
        ),
        content: Text(
          phaseDescriptions[_currentPhase],
          style: const TextStyle(fontSize: 15, height: 1.5),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bgPrimary,
            ),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.bgSecondary),
        body: Center(
          child: Text(
            _error!,
            style: const TextStyle(color: AppColors.critical),
          ),
        ),
      );
    }

    if (_simulation == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    final sim = _simulation!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bgSecondary,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                sim.simulationNumber,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(sim.title),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                sim.difficulty,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showPhaseHelp,
            icon: const Icon(Icons.help_outline, color: AppColors.accent),
            tooltip: 'Цель текущей фазы',
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Вводная (Обстоятельства инцидента)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ОБСТОЯТЕЛЬСТВА ИНЦИДЕНТА',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentCyan,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sim.circumstances,
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Переключатель 3 фаз
                Row(
                  children: [
                    _buildPhaseTab(0, 'Фаза 1: Цифровые улики'),
                    const SizedBox(width: 12),
                    _buildPhaseTab(1, 'Фаза 2: Опрос фигурантов'),
                    const SizedBox(width: 12),
                    _buildPhaseTab(2, 'Фаза 3: Цепочка MITRE и отчёт SOC'),
                  ],
                ),
                const SizedBox(height: 20),

                // Контент активной фазы
                Expanded(child: _buildCurrentPhaseBody(sim)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseTab(int index, String label) {
    final isSelected = _currentPhase == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentPhase = index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accent : AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.accent : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? AppColors.bgPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentPhaseBody(SocSimulation sim) {
    if (_currentPhase == 0) {
      return _buildPhase1Evidence(sim);
    } else if (_currentPhase == 1) {
      return _buildPhase2Interviews(sim);
    } else {
      return const Center(
        child: Text(
          'Здесь будет конструктор цепочки MITRE ATT&CK и выбор итогового отчёта SOC',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    }
  }

  // ФАЗА 1: Цифровые улики
  Widget _buildPhase1Evidence(SocSimulation sim) {
    final evidence = sim.digitalEvidence[_selectedEvidenceIndex];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Левое меню источников
        SizedBox(
          width: 280,
          child: ListView.separated(
            itemCount: sim.digitalEvidence.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = sim.digitalEvidence[index];
              final isSelected = index == _selectedEvidenceIndex;

              return InkWell(
                onTap: () => setState(() => _selectedEvidenceIndex = index),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.bgTertiary
                        : AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? AppColors.accent : AppColors.border,
                    ),
                  ),
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isSelected
                          ? AppColors.accent
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 20),

        // Правая область просмотра улики
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: evidence.isTable
                  ? AppColors.bgSecondary
                  : const Color(0xFF05070D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: SingleChildScrollView(
              child: evidence.isTable
                  ? _buildEvidenceTable(evidence.tableRows)
                  : SelectableText(
                      evidence.logLines.join('\n\n'),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.accentCyan,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEvidenceTable(List<Map<String, String>> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows.map((row) {
        final entries = row.entries.toList();
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.bgTertiary,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: entries.map((entry) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SelectableText(
                    entry.value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: entry == entries.first
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: entry == entries.first
                          ? AppColors.accent
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPhase2Interviews(SocSimulation sim) {
    return ListView.separated(
      itemCount: sim.interviewees.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final person = sim.interviewees[index];
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    person.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgTertiary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      person.position,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...List.generate(person.interviewResults.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. ',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          person.interviewResults[i],
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
