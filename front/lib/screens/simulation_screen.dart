import 'package:material_ui/material_ui.dart';

import '../models/soc_simulation.dart';
import '../theme/app_colors.dart';
import '../utils/score_calculator.dart';

class SimulationScreen extends StatefulWidget {
  final String assetPath;

  const SimulationScreen({super.key, required this.assetPath});

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  SocSimulation? _simulation;
  String? _error;

  int _currentPhase = 0;
  int _selectedEvidenceIndex = 0;

  late List<MitreRow> _userOrderedRows;
  int? _selectedReportIndex;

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
        _userOrderedRows = List<MitreRow>.from(sim.task1.mixedRows);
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
      return _buildPhase3Tasks(sim);
    }
  }

  Widget _buildPhase1Evidence(SocSimulation sim) {
    final evidence = sim.digitalEvidence[_selectedEvidenceIndex];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 280,
          child: ListView.separated(
            itemCount: sim.digitalEvidence.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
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
      separatorBuilder: (_, _) => const SizedBox(height: 16),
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

  Widget _buildPhase3Tasks(SocSimulation sim) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Задание 1. Восстановление цепочки MITRE ATT&CK Enterprise',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Расположите действия атакующего в хронологическом порядке (от получения доступа до передачи данных) с помощью стрелок:',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          ...List.generate(_userOrderedRows.length, (index) {
            final row = _userOrderedRows[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.accent.withValues(alpha: 0.2),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '[${row.letter}] ${row.technique}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.bold,
                                color: AppColors.accentCyan,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.bgTertiary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                row.tactic,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          row.attackerAction,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      IconButton(
                        onPressed: index > 0
                            ? () => _moveMitreRow(index, index - 1)
                            : null,
                        icon: const Icon(Icons.keyboard_arrow_up),
                        tooltip: 'Поднять выше',
                      ),
                      IconButton(
                        onPressed: index < _userOrderedRows.length - 1
                            ? () => _moveMitreRow(index, index + 1)
                            : null,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        tooltip: 'Опустить ниже',
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 32),

          const Text(
            'Задание 2. Выбор итогового отчёта SOC и мер реагирования',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'На основании цифровых улик и результатов опроса выберите наиболее обоснованный вариант отчёта:',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          ...List.generate(sim.task2.options.length, (index) {
            final option = sim.task2.options[index];
            final isSelected = _selectedReportIndex == index;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: InkWell(
                onTap: () => setState(() => _selectedReportIndex = index),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.accent : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Вариант ${option.letter}. ${option.title}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        option.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Предлагаемые меры реагирования:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...option.solution.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '— $s',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 20),

          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _confirmAndFinish(sim),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.bgPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text(
                'Завершить расследование и получить оценку',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _moveMitreRow(int oldIndex, int newIndex) {
    if (newIndex < 0 || newIndex >= _userOrderedRows.length) return;
    setState(() {
      final item = _userOrderedRows.removeAt(oldIndex);
      _userOrderedRows.insert(newIndex, item);
    });
  }

  void _confirmAndFinish(SocSimulation sim) {
    if (_selectedReportIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Выберите один из вариантов итогового отчёта SOC в Задании 2!',
          ),
          backgroundColor: AppColors.high,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: const Text('Завершить расследование?'),
        content: const Text(
          'Убедитесь, что вы сопоставили все цифровые улики, показания сотрудников, хронологию MITRE ATT&CK и меры реагирования.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Вернуться и проверить',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _showFinalReportDialog(sim);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bgPrimary,
            ),
            child: const Text('Подтвердить и сдать отчёт'),
          ),
        ],
      ),
    );
  }

  void _showFinalReportDialog(SocSimulation sim) {
    final userSequence = _userOrderedRows.map((r) => r.letter).toList();
    final chosenReport = sim.task2.options[_selectedReportIndex!];
    final correctReport = sim.task2.options.firstWhere((o) => o.isCorrect);

    final result = ScoreCalculator.calculate(
      userSequence: userSequence,
      correctSequence: sim.task1.correctSequence,
      isReportCorrect: chosenReport.isCorrect,
    );

    final scoreColor = result.totalScore >= 75
        ? AppColors.low
        : (result.totalScore >= 60 ? AppColors.medium : AppColors.critical);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('SOC Incident Report — ${sim.simulationNumber}'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: scoreColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${result.totalScore} / 100 баллов',
                style: TextStyle(
                  color: scoreColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 700,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Оценка: ${result.verdict}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                  ),
                ),
                const Divider(height: 24, color: AppColors.border),
                Text(
                  'Ваша последовательность MITRE: ${userSequence.join(" → ")}',
                ),
                Text(
                  'Эталонная последовательность: ${sim.task1.correctSequence.join(" → ")}',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Ваш выбор отчёта: Вариант ${chosenReport.letter} — ${chosenReport.title}',
                ),
                const SizedBox(height: 8),
                Text(
                  'Верное решение: Вариант ${correctReport.letter} — ${correctReport.title}',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Рекомендуемые меры реагирования:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                ...correctReport.solution.map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $step',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, result.totalScore);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bgPrimary,
            ),
            child: const Text('Вернуться на дашборд'),
          ),
        ],
      ),
    );
  }
}
