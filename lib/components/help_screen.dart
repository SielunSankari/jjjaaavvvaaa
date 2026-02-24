import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'О шифре',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Шифр Цезаря',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'Что это?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Шифр Цезаря — один из самых простых и известных методов шифрования. '
                'Название происходит от имени Гая Юлия Цезаря, который использовал этот метод для секретной переписки. '
                'Принцип шифра заключается в сдвиге каждой буквы исходного текста на фиксированное число позиций в алфавите.',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 16),

              Center(
                child: Image.asset(
                  'assets/caesar_example.png',
                  width: 250,
                  height: 120,
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Безопасность',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Сегодня шифр Цезаря считается крайне небезопасным для защиты информации. '
                'Любой, кто знает метод сдвига, может быстро расшифровать сообщение. '
                'Он используется преимущественно в образовательных целях и для простых головоломок, а не для реальной криптозащиты.',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 16),

              const Text(
                'Применение',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Шифр Цезаря применялся для коротких сообщений и военных приказов в древности. '
                'Сейчас его чаще используют для обучения основам криптографии, программирования и логических игр. '
                'Распределение букв в типичном образце текста на английском языке имеет характерный и предсказуемый вид. '
                'Шифр Цезаря «поворачивает» это распределение, и возможно определить сдвиг, проверяя график частотностей для каждого из возможных сдвигов.',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 24),

              Center(
                child: Image.asset(
                  'assets/lock_icon.png',
                  width: 280,
                  height: 280,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
