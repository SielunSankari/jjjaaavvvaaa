import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_service.dart';
import 'components/app_top_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<void> _loginUser(AppService appService, int i) async {
    await appService.signIn(i);
    setState(() {});
  }

  Future<void> _signOut(AppService appService) async {
    await appService.signOut();
    setState(() {});
  }

  String _getUserLabel(String email) {
    if (email.contains('test_1')) return 'Батыр';
    if (email.contains('test_2')) return 'Дамир';
    return 'Chat';
  }

  Widget _buildUserAvatar(String email) {
    final String avatarText;
    if (email.contains('test_1')) {
      avatarText = 'Б';
    } else if (email.contains('test_2')) {
      avatarText = 'Д';
    } else {
      avatarText = '?';
    }

    return CircleAvatar(
      radius: 48,
      backgroundColor: const Color(0xFF0059F7),
      child: Text(
        avatarText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF000000);
    const Color secondaryTextColor = Color(0xFF8E8E93);

    final appService = context.read<AppService>();
    final userEmail = appService.isAuthentificated()
        ? appService.getCurrentUserEmail()
        : '';
    final titleText = appService.isAuthentificated()
        ? _getUserLabel(userEmail)
        : 'Chat';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Верхняя панель
            const AppTopBar(),
            const SizedBox(height: 24),

            // Профиль пользователя
            if (appService.isAuthentificated()) ...[
              _buildUserAvatar(userEmail),
              const SizedBox(height: 20),
              Text(
                titleText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              // Почта скрыта: не показываем реальный email
              Text(
                'Почта скрыта',
                style: const TextStyle(
                  color: secondaryTextColor,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 30),
            ],

            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Кнопка создания пользователей (только если не вошёл)
                    if (!appService.isAuthentificated())
                      _buildActionCard(
                        icon: Icons.person_add_rounded,
                        title: 'Создать пользователей',
                        subtitle: 'Подготовка тестовых аккаунтов',
                        onTap: appService.createUsers,
                      ),

                    const SizedBox(height: 12),

                    _buildActionCard(
                      icon: Icons.smart_toy_rounded,
                      title: 'Bot (Groq + Caesar)',
                      subtitle: 'Ты пишешь обычным, бот отвечает шифром',
                      onTap: () => Navigator.of(context).pushNamed('/bot'),
                    ),

                    const SizedBox(height: 20),

                    // Кнопки входа (скрываем почту в карточках)
                    if (!appService.isAuthentificated()) ...[
                      _buildUserButton(
                        name: 'Батыр',
                        email: 'test_1@example.com',
                        onTap: () => _loginUser(appService, 1),
                        hideEmail: true, // почта скрыта
                      ),
                      const SizedBox(height: 8),
                      _buildUserButton(
                        name: 'Дамир',
                        email: 'test_2@example.com',
                        onTap: () => _loginUser(appService, 2),
                        hideEmail: true, // почта скрыта
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Переход в чат
                    _buildActionCard(
                      icon: Icons.chat_bubble_rounded,
                      title: 'Перейти в чат',
                      subtitle: 'Начать общение',
                      onTap: () => Navigator.of(context).pushNamed('/chat'),
                    ),

                    const SizedBox(height: 12),

                    // Новая кнопка: Шифратор
                    _buildActionCard(
                      icon: Icons.lock_rounded,
                      title: 'Шифратор',
                      subtitle: 'Зашифровать и расшифровать сообщения',
                      onTap: () =>
                          Navigator.of(context).pushNamed('/decoder_screen'),
                    ),

                    const SizedBox(height: 12),

                    // Новая кнопка: О проекте
                    _buildActionCard(
                      icon: Icons.info_outline_rounded,
                      title: 'О проекте',
                      subtitle: 'Описание и цели Caesargram',
                      onTap: () => Navigator.of(context).pushNamed('/help_screen'),
                    ),

                    const Spacer(),

                    // Кнопка выхода
                    if (appService.isAuthentificated())
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 20),
                        child: OutlinedButton(
                          onPressed: () => _signOut(appService),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Выйти из аккаунта',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color.fromRGBO(37, 37, 39, 1),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      const Color.fromARGB(255, 0, 89, 247).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: const Color.fromARGB(255, 0, 89, 247),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF8E8E93),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF8E8E93),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserButton({
    required String name,
    required String email,
    required VoidCallback onTap,
    bool hideEmail = false,
  }) {
    return Card(
      color: const Color.fromRGBO(37, 37, 39, 1),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color.fromARGB(255, 0, 89, 247),
                child: Text(
                  name.isNotEmpty ? name[0] : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (!hideEmail) const SizedBox(height: 2),
                    if (!hideEmail)
                      Text(
                        email,
                        style: const TextStyle(
                          color: Color(0xFF8E8E93),
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color:
                      const Color.fromARGB(255, 0, 89, 247).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        const Color.fromARGB(255, 0, 89, 247).withOpacity(0.3),
                  ),
                ),
                child: const Text(
                  'Войти',
                  style: TextStyle(
                    color: Color.fromARGB(255, 0, 89, 247),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
