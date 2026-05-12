import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'home_screen.dart';

class ResultScreen extends StatelessWidget {
  final bool isSuccess;
  final String title;
  final String subtitle;
  final String message;
  final int? userId;
  final String? email;
  final double? confidence;

  const ResultScreen({
    super.key,
    required this.isSuccess,
    required this.title,
    required this.subtitle,
    required this.message,
    this.userId,
    this.email,
    this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = isSuccess ? const Color(0xFF00E5FF) : const Color(0xFFFF4B6E);
    final Color successGreen = const Color(0xFF00E676);
    final Color iconColor = isSuccess ? successGreen : const Color(0xFFFF4B6E);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;

    return Scaffold(
      body: Stack(
        children: [
          // Background glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    iconColor.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),

                  // ── Status icon ────────────────────────────────────
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconColor.withOpacity(0.12),
                      border: Border.all(color: iconColor.withOpacity(0.4), width: 2),
                    ),
                    child: Icon(
                      isSuccess ? Icons.check_rounded : Icons.close_rounded,
                      color: iconColor,
                      size: 52,
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0, 0),
                        end: const Offset(1, 1),
                        duration: 500.ms,
                        curve: Curves.elasticOut,
                      )
                      .fadeIn(),

                  const SizedBox(height: 24),

                  // ── Title ──────────────────────────────────────────
                  Text(
                    title,
                    style: GoogleFonts.orbitron(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: iconColor,
                      letterSpacing: 1,
                    ),
                    textAlign: TextAlign.center,
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),

                  const SizedBox(height: 8),

                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 18,
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ).animate(delay: 300.ms).fadeIn(),

                  const SizedBox(height: 32),

                  // ── Info card ──────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent.withOpacity(0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (userId != null)
                          _InfoRow(label: 'User ID', value: '#$userId', accent: accent),
                        if (email != null) ...[
                          const SizedBox(height: 12),
                          _InfoRow(label: 'Email', value: email!, accent: accent),
                        ],
                        const SizedBox(height: 12),
                        _InfoRow(
                          label: 'Status',
                          value: isSuccess ? '✅  Verified' : '❌  Not Found',
                          accent: accent,
                        ),
                      ],
                    ),
                  ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.2),

                  // ── Confidence gauge ───────────────────────────────
                  if (confidence != null) ...[
                    const SizedBox(height: 24),
                    _ConfidenceGauge(confidence: confidence!, accent: accent)
                        .animate(delay: 500.ms)
                        .fadeIn(),
                  ],

                  const SizedBox(height: 20),

                  // ── Message ────────────────────────────────────────
                  Text(
                    message,
                    style: TextStyle(
                      color: textColor.withOpacity(isDark ? 0.5 : 0.62),
                      fontSize: 13,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ).animate(delay: 600.ms).fadeIn(),

                  const Spacer(),

                  // ── Back to home ───────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (_) => false,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.cardColor,
                        foregroundColor: textColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: accent.withOpacity(0.4)),
                        ),
                      ),
                      child: Text(
                        'BACK TO HOME',
                        style: GoogleFonts.orbitron(
                          fontSize: 13,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ).animate(delay: 700.ms).fadeIn().slideY(begin: 0.3),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _InfoRow({required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: textColor.withOpacity(isDark ? 0.45 : 0.58), fontSize: 13),
        ),
        Text(
          value,
          style: TextStyle(
            color: accent,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ConfidenceGauge extends StatelessWidget {
  final double confidence;
  final Color accent;

  const _ConfidenceGauge({required this.confidence, required this.accent});

  @override
  Widget build(BuildContext context) {
    final percent = confidence.clamp(0.0, 1.0);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          'Match Confidence',
          style: TextStyle(
            color: textColor.withOpacity(isDark ? 0.45 : 0.58),
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        CircularPercentIndicator(
          radius: 60,
          lineWidth: 10,
          percent: percent,
          center: Text(
            '${(percent * 100).toStringAsFixed(1)}%',
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          progressColor: accent,
          backgroundColor: accent.withOpacity(0.15),
          circularStrokeCap: CircularStrokeCap.round,
          animation: true,
          animationDuration: 1200,
        ),
      ],
    );
  }
}
