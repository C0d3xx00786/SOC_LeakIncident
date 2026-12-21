import 'package:material_ui/material_ui.dart';
import '../models/simulation_step.dart';
import '../theme/app_colors.dart';

class SimulationScreen extends StatefulWidget {
  final String title;

  const SimulationScreen({super.key, required this.title});

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  int _currentStepIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;

  // демо данные
  final List<SimulationStep> _demoSteps = const [
    SimulationStep(
      stepTitle: 'Этап 1: Первичный анализ логов',
      situation: 'Система мониторинга зафиксировала всплеск ошибок 500 на веб-сервере каталога товаров. Проанализируйте фрагмент access.log.',
      logSnippet: '192.168.1.45 - - [19/Dec/2026:14:22:01] "GET /search?q=phone%27%20UNION%20SELECT%20username,password%20FROM%20users-- HTTP/1.1" 500 1420',
      question: 'Какой тип атаки зафиксирован в журнале сервера?',
      options: [
        AnswerOption(
          text: 'DDoS-атака на исчерпание полосы пропускания',
          isCorrect: false,
          explanation: 'Неверно. В логе виден единичный запрос с полезной нагрузкой в параметре URL, а не массовый флуд.',
        ),
        AnswerOption(
          text: 'SQL-инъекция (Union-based SQLi)',
          isCorrect: true,
          explanation: 'Верно! Оператор UNION SELECT в параметре поиска пытается объединить результат с таблицей users.',
        ),
        AnswerOption(
          text: 'Межсайтовый скриптинг (XSS)',
          isCorrect: false,
          explanation: 'Неверно. В запросе нет HTML-тегов или JavaScript-кода, используются конструкции языка SQL.',
        ),
      ],
    ),
    SimulationStep(
      stepTitle: 'Этап 2: Локализация и реагирование',
      situation: 'Атака подтверждена. Злоумышленник продолжает перебирать имена колонок с IP-адреса 192.168.1.45.',
      logSnippet: '[WAF ALERT] Repeated SQLi attempts from source IP: 192.168.1.45 | Target: /search',
      question: 'Какое первоочередное действие необходимо предпринять?',
      options: [
        AnswerOption(
          text: 'Заблокировать IP-адрес атакующего на WAF/файрволе и включить правило фильтрации SQLi',
          isCorrect: true,
          explanation: 'Верно! Сначала нужно остановить активную эксплуатацию уязвимости, а затем передать задачу разработчикам на внедрение параметризованных запросов.',
        ),
        AnswerOption(
          text: 'Немедленно перезагрузить физический сервер базы данных',
          isCorrect: false,
          explanation: 'Неверно. Перезагрузка приведет к простою сервиса, но после включения уязвимость останется открытой.',
        ),
      ],
    ),
  ];

  void _handleOptionTap(int index) {
    if (_selectedOptionIndex != null) return;

    setState(() {
      _selectedOptionIndex = index;
      if (_demoSteps[_currentStepIndex].options[index].isCorrect) {
        _score++;
      }
    });
  }

  void _nextStep() {
    if (_currentStepIndex < _demoSteps.length - 1) {
      setState(() {
        _currentStepIndex++;
        _selectedOptionIndex = null;
      });
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.bgSecondary,
          title: const Text('Сценарий завершен!'),
          content: Text(
            'Ваш результат: $_score из ${_demoSteps.length} правильных ответов.',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.bgPrimary,
              ),
              child: const Text('На главную'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _demoSteps[_currentStepIndex];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bgSecondary,
        title: Text(widget.title),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 24),
              child: Text(
                'Шаг ${_currentStepIndex + 1} из ${_demoSteps.length}',
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.bgSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          step.stepTitle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          step.situation,
                          style: const TextStyle(fontSize: 15, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Артефакт / Журнал событий:',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF05070D),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: SelectableText(
                            step.logSnippet,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              color: AppColors.accentCyan,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),

                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.bgSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          step.question,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ...List.generate(step.options.length, (index) {
                          final option = step.options[index];
                          final isSelected = _selectedOptionIndex == index;
                          Color borderColor = AppColors.border;

                          if (_selectedOptionIndex != null) {
                            if (option.isCorrect) {
                              borderColor =
                                  AppColors.low;
                            } else if (isSelected) {
                              borderColor =
                                  AppColors.critical;
                            }
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () => _handleOptionTap(index),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.bgTertiary,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  option.text,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ),
                          );
                        }),

                        if (_selectedOptionIndex != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.bgPrimary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              step.options[_selectedOptionIndex!].explanation,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _nextStep,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: AppColors.bgPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              _currentStepIndex < _demoSteps.length - 1
                                  ? 'Следующий шаг'
                                  : 'Завершить инцидент',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
