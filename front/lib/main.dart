import 'package:material_ui/material_ui.dart';
import 'theme/app_colors.dart';
import 'widgets/app_header.dart';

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
            child: Center(
              child: Text(
                'Выбран раздел: $_selectedNavIndex',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
