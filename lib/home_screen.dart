import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import 'recognize_screen.dart';
import 'register_screen.dart';
import 'theme_controller.dart';
import 'users_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: ValueListenableBuilder<ThemeMode>(
                  valueListenable: ThemeController.mode,
                  builder: (context, mode, _) {
                    final isDarkMode = mode == ThemeMode.dark;
                    return IconButton.filledTonal(
                      tooltip: isDarkMode ? 'Light theme' : 'Dark theme',
                      onPressed: ThemeController.toggle,
                      icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'FACE ID',
                style: GoogleFonts.orbitron(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF00BFA5),
                  letterSpacing: 6,
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0),
              Text(
                'Biometric Recognition System',
                style: TextStyle(
                  color: textColor.withOpacity(
                    Theme.of(context).brightness == Brightness.dark ? 0.5 : 0.62,
                  ),
                  fontSize: 13,
                  letterSpacing: 2,
                ),
              ).animate(delay: 200.ms).fadeIn(),
              const SizedBox(height: 64),
              _MenuCard(
                icon: Icons.face_retouching_natural,
                title: 'Register Face',
                subtitle: 'Add a new user to the system',
                color: const Color(0xFF00BFA5),
                delay: 300,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
              ),
              const SizedBox(height: 16),
              _MenuCard(
                icon: Icons.fingerprint,
                title: 'Recognize Face',
                subtitle: 'Identify who you are',
                color: const Color(0xFF5E35B1),
                delay: 450,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RecognizeScreen()),
                ),
              ),
              const SizedBox(height: 16),
              _MenuCard(
                icon: Icons.people_outline,
                title: 'Registered Users',
                subtitle: 'View & manage user database',
                color: const Color(0xFF00897B),
                delay: 600,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UsersScreen()),
                ),
              ),
              const Spacer(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final int delay;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.delay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(isDark ? 0.3 : 0.2)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(isDark ? 0.08 : 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.4)),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: textColor.withOpacity(isDark ? 0.45 : 0.58),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color.withOpacity(0.6), size: 16),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: delay))
        .fadeIn(duration: 500.ms)
        .slideX(begin: 0.2, end: 0);
  }
}
