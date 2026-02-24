// lib/components/app_top_bar.dart
import 'package:flutter/material.dart';

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    const Color panelColor = Color.fromRGBO(20, 20, 20, 1);
    const Color primaryColor = Color.fromARGB(255, 0, 89, 247);

    return Material(
      color: panelColor,
      child: Container(
        width: double.infinity,
        height: 82,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              child: ClipOval(
                child: Image.asset(
                  'assets/logo.png', // путь к твоему логотипу
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'caesargram',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
