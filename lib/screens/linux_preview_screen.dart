import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LinuxPreviewScreen extends StatelessWidget {
  const LinuxPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7EFE4), Color(0xFFE2E2D7), Color(0xFFD5E4D8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PAIRPULSE',
                  style: textTheme.labelLarge?.copyWith(
                    letterSpacing: 2.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Linux preview mode',
                  style: GoogleFonts.fraunces(
                    fontSize: 42,
                    height: 1.02,
                    color: const Color(0xFF201913),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'This desktop build is available for UI review, but the live Firebase stack in this project is not configured for native Linux plugins.',
                  style: textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: ListView(
                    children: const [
                      _PreviewCard(
                        icon: Icons.visibility_rounded,
                        title: 'What you can test here',
                        body:
                            'Layout, typography, spacing direction, visual hierarchy, and overall desktop rendering.',
                      ),
                      SizedBox(height: 14),
                      _PreviewCard(
                        icon: Icons.warning_amber_rounded,
                        title: 'What is disabled on Linux',
                        body:
                            'Firebase Auth, Firestore sync, notifications, guest/app state providers, Google sign-in, and couple-code pairing.',
                      ),
                      SizedBox(height: 14),
                      _PreviewCard(
                        icon: Icons.phone_iphone_rounded,
                        title: 'Where to test the real flow',
                        body:
                            'Use Android, iOS, or Chrome/web for the full explore, Google, email, and couple-code experience.',
                      ),
                    ],
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Platform note',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Linux support would require adding desktop-compatible backend/auth integrations or a dedicated local preview mode backed by mock data.',
                          style: textTheme.bodyMedium?.copyWith(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F0EB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: const Color(0xFF265847)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
