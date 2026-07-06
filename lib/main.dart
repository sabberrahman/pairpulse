import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/pair_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/pair_repository.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux) {
    runApp(const PairPulseApp(isLinuxPreview: true));
    return;
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final pairRepository = PairRepository();
  final notificationService = NotificationService(
    pairRepository: pairRepository,
  );
  await notificationService.initialize();

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthRepository()),
        Provider(create: (_) => pairRepository),
        Provider(create: (_) => notificationService),
        ChangeNotifierProxyProvider3<
          AuthRepository,
          PairRepository,
          NotificationService,
          PairProvider
        >(
          create: (context) => PairProvider(
            authRepository: context.read<AuthRepository>(),
            pairRepository: pairRepository,
            notificationService: notificationService,
          ),
          update: (_, authRepo, pairRepo, notificationService, provider) {
            provider ??= PairProvider(
              authRepository: authRepo,
              pairRepository: pairRepo,
              notificationService: notificationService,
            );
            return provider;
          },
        ),
      ],
      child: const PairPulseApp(),
    ),
  );
}
