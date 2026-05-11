import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'register_screen.dart';
import 'recognize_screen.dart';
import 'users_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Animated background ──────────────────────────────────────
          _BackgroundGrid(),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),

                  // ── Logo / title ─────────────────────────────────────
                  Text(
                    'FACE ID',
                    style: GoogleFonts.orbitron(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF00E5FF),
                      letterSpacing: 6,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: -0.3, end: 0),

                  Text(
                    'Biometric Recognition System',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 13,
                      letterSpacing: 2,
                    ),
                  ).animate(delay: 200.ms).fadeIn(),

                  const SizedBox(height: 64),

                  // ── Cards ────────────────────────────────────────────
                  _MenuCard(
                    icon: Icons.face_retouching_natural,
                    title: 'Register Face',
                    subtitle: 'Add a new user to the system',
                    color: const Color(0xFF00E5FF),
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
                    color: const Color(0xFF7C4DFF),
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
                    color: const Color(0xFF00BFA5),
                    delay: 600,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const UsersScreen()),
                    ),
                  ),

                  const Spacer(),

                  // ── Footer ───────────────────────────────────────────
                  Center(
                    child: Text(
                      'Powered by OpenCV + face_recognition',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.25),
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Background decorative grid ────────────────────────────────────────────────

class _BackgroundGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GridPainter(),
      size: Size.infinite,
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.04)
      ..strokeWidth = 1;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Cyan glow top-left
    final gradient = RadialGradient(
      colors: [
        const Color(0xFF00E5FF).withOpacity(0.15),
        Colors.transparent,
      ],
    );
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.1),
      200,
      Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(
              center: Offset(size.width * 0.15, size.height * 0.1),
              radius: 200),
        ),
    );

    // Purple glow bottom-right
    final gradient2 = RadialGradient(
      colors: [
        const Color(0xFF7C4DFF).withOpacity(0.12),
        Colors.transparent,
      ],
    );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.75),
      250,
      Paint()
        ..shader = gradient2.createShader(
          Rect.fromCircle(
              center: Offset(size.width * 0.85, size.height * 0.75),
              radius: 250),
        ),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Menu Card ─────────────────────────────────────────────────────────────────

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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF13131F),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.45),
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
