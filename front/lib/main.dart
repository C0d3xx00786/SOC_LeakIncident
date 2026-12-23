import 'package:material_ui/material_ui.dart';

import 'models/incident.dart';
import 'models/scenario.dart';
import 'models/soc_simulation.dart';
import 'models/student_profile.dart';
import 'widgets/app_header.dart';
import 'widgets/incident_card.dart';
import 'widgets/scenario_card.dart';
import 'screens/simulation_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const CyberSimApp());
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  StudentProfile? _currentUser;
  bool _isTeacher = false;

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return LoginScreen(
        onLoginSuccess: (profile, isTeacher) {
          setState(() {
            _currentUser = profile;
            _isTeacher = isTeacher;
          });
        },
      );
    }

    return HomeScreen(
      profile: _currentUser!,
      initialTeacherMode: _isTeacher,
      onLogout: () {
        setState(() {
          _currentUser = null;
          _isTeacher = false;
        });
      },
    );
  }
}

class CyberSimApp extends StatelessWidget {
  const CyberSimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeakIncident Simulator',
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
      home: const AppRoot(),
    );
  }
}

class LoadedSimItem {
  final String assetPath;
  final SocSimulation simulation;

  const LoadedSimItem({required this.assetPath, required this.simulation});
}

class HomeScreen extends StatefulWidget {
  final StudentProfile profile;
  final bool initialTeacherMode;
  final VoidCallback onLogout;

  const HomeScreen({
    super.key,
    required this.profile,
    required this.initialTeacherMode,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;
  final ScrollController _scrollController = ScrollController();

  final List<String> _assetPaths = const [
    ////'data/soc_014.json',
    ////'data/soc_026.json',
    ////'data/soc_054.json',
    ////'data/soc_074.json',
    ////'data/soc_081.json',
    'data/levels/SOC-014.json',
    'data/levels/SOC-026.json',
    'data/levels/SOC-054.json',
    'data/levels/SOC-074.json',
    'data/levels/SOC-081.json',
  ];

  List<LoadedSimItem> _loadedSims = [];
  bool _isLoading = true;

  final Map<String, int> _completedScores = {};

  @override
  void initState() {
    super.initState();
    _loadAllSimulations();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAllSimulations() async {
    final List<LoadedSimItem> result = [];
    for (final path in _assetPaths) {
      try {
        final sim = await SocSimulation.loadFromAsset(path);
        result.add(LoadedSimItem(assetPath: path, simulation: sim));
      } catch (e) {
        debugPrint('Не удалось загрузить $path: $e');
      }
    }
    setState(() {
      _loadedSims = result;
      _isLoading = false;
    });
  }

  Future<void> _openSimulation(LoadedSimItem item) async {
    final score = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (context) => SimulationScreen(assetPath: item.assetPath),
      ),
    );

    if (score != null) {
      setState(() {
        _completedScores[item.simulation.simulationNumber] = score;
      });
    }
  }

  void _onNavTap(int index) {
    setState(() => _selectedNavIndex = index);
    final targetOffset = index == 0 ? 0.0 : (index == 1 ? 420.0 : 950.0);
    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  IncidentSeverity _mapDifficultyToSeverity(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'высокий':
        return IncidentSeverity.critical;
      case 'средний':
        return IncidentSeverity.medium;
      default:
        return IncidentSeverity.low;
    }
  }

  // * пускай будут эмодзи
  String _getScenarioIcon(String simNumber) {
    switch (simNumber) {
      case 'SOC-014':
        return '🕵️';
      case 'SOC-026':
        return '📤';
      case 'SOC-054':
        return '🎭';
      case 'SOC-074':
        return '💻';
      case 'SOC-081':
        return '📎';
      default:
        return '🛡️';
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Добавить блок статистики и отправлять средний бал
    //double avgScore = 0;
    /* 
    if (_completedScores.isNotEmpty) {
      final sum = _completedScores.values.reduce((a, b) => a + b);
      avgScore = sum / _completedScores.length;
    }
    */

    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            selectedIndex: _selectedNavIndex,
            onNavTap: _onNavTap,
            name: widget.profile.name,
            userInitials: widget.profile.initials,
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  )
                : SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1400),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Активные инциденты',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_loadedSims.isEmpty)
                              const Text(
                                'Не найдены JSON-файлы в папке data/. Проверьте имена файлов.',
                                style: TextStyle(color: AppColors.critical),
                              )
                            else
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: List.generate(
                                    _loadedSims.length > 3
                                        ? 3
                                        : _loadedSims.length,
                                    (index) {
                                      final item = _loadedSims[index];
                                      final sim = item.simulation;
                                      final score =
                                          _completedScores[sim
                                              .simulationNumber];

                                      final incidentModel = Incident(
                                        id: sim.simulationNumber,
                                        title:
                                            '${sim.simulationNumber}: ${sim.title}',
                                        description: sim.circumstances,
                                        timeAgo: sim.difficulty,
                                        status: score != null
                                            ? 'Завершён ($score б.)'
                                            : 'Требует анализа',
                                        severity: _mapDifficultyToSeverity(
                                          sim.difficulty,
                                        ),
                                      );

                                      return Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: index < 2 ? 20 : 0,
                                          ),
                                          child: IncidentCard(
                                            incident: incidentModel,
                                            onActionTap: () =>
                                                _openSimulation(item),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),

                            const SizedBox(height: 48),

                            const Text(
                              'Библиотека сценариев',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Wrap(
                              spacing: 20,
                              runSpacing: 20,
                              children: _loadedSims.map((item) {
                                final sim = item.simulation;
                                final score =
                                    _completedScores[sim.simulationNumber];

                                final scenarioModel = Scenario(
                                  id: sim.simulationNumber,
                                  icon: _getScenarioIcon(sim.simulationNumber),
                                  title:
                                      '${sim.simulationNumber} — ${sim.title}',
                                  description: sim.circumstances,
                                  level: sim.difficulty,
                                  duration: score != null
                                      ? 'Пройдено: $score/100'
                                      : '3 фазы',
                                );

                                return SizedBox(
                                  width: 330,
                                  height: 310,
                                  child: ScenarioCard(
                                    scenario: scenarioModel,
                                    onStartTap: () => _openSimulation(item),
                                  ),
                                );
                              }).toList(),
                            ),

                            const SizedBox(height: 48),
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
