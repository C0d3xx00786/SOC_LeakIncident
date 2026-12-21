import 'package:material_ui/material_ui.dart';

import 'theme/app_colors.dart';
import 'widgets/app_header.dart';
import 'models/incident.dart';
import 'widgets/incident_card.dart';
import 'models/scenario.dart';
import 'widgets/scenario_card.dart';
import 'screens/simulation_screen.dart';

void main() {
  runApp(const CyberSimApp());
}

class CyberSimApp extends StatelessWidget {
  const CyberSimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ИБ Симулятор',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bgPrimary,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          surface: AppColors.bgSecondary,
        ),
        textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;

  final List<Incident> _incidents = const [
    Incident(
      id: '1',
      title: 'SQL-инъекция на веб-сервере',
      description:
          'Обнаружена попытка эксплуатации уязвимости в параметре поиска',
      timeAgo: '2 часа назад',
      status: 'В работе',
      severity: IncidentSeverity.critical,
    ),
    Incident(
      id: '2',
      title: 'Подозрительная активность в сети',
      description: 'Аномальные исходящие соединения с внутреннего сервера',
      timeAgo: '5 часов назад',
      status: 'Новый',
      severity: IncidentSeverity.high,
    ),
    Incident(
      id: '3',
      title: 'Фишинговая рассылка',
      description: 'Массовая рассылка подозрительных писем сотрудникам',
      timeAgo: '1 день назад',
      status: 'Завершен',
      severity: IncidentSeverity.medium,
    ),
  ];

  final List<Scenario> _scenarios = const [
    Scenario(
      id: 's1',
      icon: '🔒',
      title: 'Анализ вредоносного ПО',
      description:
          'Изучение и анализ образца вредоносного программного обеспечения',
      level: 'Начальный',
      duration: '45 мин',
    ),
    Scenario(
      id: 's2',
      icon: '🌐',
      title: 'Реагирование на DDoS',
      description:
          'Действия при распределенной атаке типа "отказ в обслуживании"',
      level: 'Средний',
      duration: '60 мин',
    ),
    Scenario(
      id: 's3',
      icon: '🔍',
      title: 'Форензика инцидента',
      description:
          'Расследование и сбор доказательств после компрометации системы',
      level: 'Продвинутый',
      duration: '90 мин',
    ),
    Scenario(
      id: 's4',
      icon: '📧',
      title: 'Анализ фишинга',
      description: 'Исследование фишинговых писем и определение векторов атаки',
      level: 'Начальный',
      duration: '30 мин',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            selectedIndex: _selectedNavIndex,
            onNavTap: (index) {
              setState(() {
                _selectedNavIndex = index;
              });
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Активные инциденты',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              // TODO: Переход на инцидент
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.accent,
                              side: const BorderSide(color: AppColors.accent),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Все инциденты'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Пример для первой карточки инцидента:
                            Expanded(
                              child: IncidentCard(
                                incident: _incidents[0],
                                onActionTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SimulationScreen(
                                            assetPath: 'data/SOC-014.json',
                                          ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: IncidentCard(
                                incident: _incidents[1],
                                onActionTap: () => debugPrint(
                                  'Открыт: ${_incidents[1].title}',
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: IncidentCard(
                                incident: _incidents[2],
                                onActionTap: () => debugPrint(
                                  'Открыт: ${_incidents[2].title}',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 48),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Библиотека сценариев',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.accent,
                              side: const BorderSide(color: AppColors.accent),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Все сценарии'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ScenarioCard(
                                scenario: _scenarios[0],
                                onStartTap: () =>
                                    debugPrint('Старт: ${_scenarios[0].title}'),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: ScenarioCard(
                                scenario: _scenarios[1],
                                onStartTap: () =>
                                    debugPrint('Старт: ${_scenarios[1].title}'),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: ScenarioCard(
                                scenario: _scenarios[2],
                                onStartTap: () =>
                                    debugPrint('Старт: ${_scenarios[2].title}'),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: ScenarioCard(
                                scenario: _scenarios[3],
                                onStartTap: () =>
                                    debugPrint('Старт: ${_scenarios[3].title}'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
