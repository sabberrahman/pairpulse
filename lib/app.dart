import 'package:flutter/material.dart';

import 'screens/auth_gate.dart';
import 'screens/linux_preview_screen.dart';
import 'theme/app_theme.dart';

class PairPulseApp extends StatelessWidget {
  const PairPulseApp({super.key, this.isLinuxPreview = false});

  final bool isLinuxPreview;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PairPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: isLinuxPreview ? const LinuxPreviewScreen() : const AuthGate(),
    );
  }
}
