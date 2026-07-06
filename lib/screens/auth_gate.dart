import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pair_provider.dart';
import 'connect_screen.dart';
import 'guest_explore_screen.dart';
import 'pair_home_screen.dart';
import 'sign_in_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PairProvider>(
      builder: (context, provider, _) {
        if (provider.isGuestMode) {
          return const GuestExploreScreen();
        }

        if (!provider.isAuthenticated) {
          return const SignInScreen();
        }

        if (!provider.isPaired) {
          return const ConnectScreen();
        }

        return const PairHomeScreen();
      },
    );
  }
}
