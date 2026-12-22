import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class AppHeader extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onNavTap;
  final String name;
  final String userInitials;

  const AppHeader({
    super.key,
    required this.selectedIndex,
    required this.onNavTap,
    required this.name,
    required this.userInitials,
  });

  @override
  Widget build(BuildContext context) {
    final navItems = ['Дашборд', 'Библиотека', 'Статистика', 'Профиль'];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Center(
        child: ConstrainedBox(
          // TODO: Сделать анимацию для кнопок
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('🛡️', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [AppColors.accent, AppColors.accentCyan],
                    ).createShader(bounds),
                    child: const Text(
                      'ИБ Симулятор',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Важно для работы ShaderMask
                      ),
                    ),
                  ),
                ],
              ),

              Row(
                children: List.generate(navItems.length, (index) {
                  final isActive = selectedIndex == index;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: InkWell(
                      onTap: () => onNavTap(index),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: isActive
                                  ? AppColors.accent
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          navItems[index],
                          style: TextStyle(
                            color: isActive
                                ? AppColors.accent
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      // TODO: Переключение темы
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.bgTertiary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    icon: const Icon(Icons.wb_sunny_outlined, size: 20),
                    tooltip: 'Сменить тему',
                  ),
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgTertiary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppColors.accent, AppColors.accentCyan],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'ИС',
                            style: TextStyle(
                              color: AppColors.bgPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Иван С.',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
