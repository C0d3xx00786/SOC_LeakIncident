import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/student_profile.dart';
import '../theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  final void Function(StudentProfile profile, bool isTeacher) onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final login = _loginController.text.trim();
    final password = _passwordController.text;

    if (login.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Введите логин и пароль');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      File? backendExe;
      final devExe = File('../back/bin/Release/net8.0/auth_cli.exe');
      final releaseExe = File('back/auth_cli.exe');

      if (await devExe.exists()) {
        backendExe = devExe;
      } else if (await releaseExe.exists()) {
        backendExe = releaseExe;
      }

      if (backendExe != null) {
        final result = await Process.run(backendExe.path, [login, password]);
        final output = result.stdout.toString().trim();

        if (result.exitCode == 0 && output == 'OK') {
          final profile = await StudentProfile.loadFromDisk();
          widget.onLoginSuccess(
            profile,
            login.toLowerCase().contains('teacher'),
          );
          return;
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage = output.isNotEmpty
                ? output
                : 'Неверный логин или пароль';
          });
          return;
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Модуль авторизации (auth_cli.exe) не найден. Используйте гостевой вход.';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Ошибка авторизации: $e';
      });
    }
  }

  Future<void> _handleGuestLogin() async {
    final existingProfile = await StudentProfile.loadFromDisk();
    final guestProfile = existingProfile.name != 'Иван Смирнов'
        ? existingProfile
        : const StudentProfile(
            name: 'Гость (Демо)',
            easyCompletedTasks: 0,
            mediumCompletedTasks: 0,
            hardCompletedTasks: 0,
            scorePercent: 0,
          );

    widget.onLoginSuccess(guestProfile, false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Text('🛡️', style: TextStyle(fontSize: 48))),
              const SizedBox(height: 12),
              const Text(
                'ИБ Симулятор',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Авторизация в системе обучения SOC',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 28),

              TextField(
                controller: _loginController,
                decoration: InputDecoration(
                  labelText: 'Логин',
                  filled: true,
                  fillColor: AppColors.bgTertiary,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onSubmitted: (_) => _handleLogin(),
                decoration: InputDecoration(
                  labelText: 'Пароль',
                  filled: true,
                  fillColor: AppColors.bgTertiary,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.critical,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const SizedBox(height: 24),

              FilledButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.bgPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.bgPrimary,
                        ),
                      )
                    : const Text(
                        'Войти в систему',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: _isLoading ? null : _handleGuestLogin,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.person_outline, size: 18),
                label: const Text(
                  'Войти как гость',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
