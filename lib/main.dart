import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'utils/premium_design_system.dart';
import 'providers/theme_provider.dart';
import 'providers/vehicle_provider.dart';
import 'router/app_router.dart';
import 'services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase init: $e');
  }

  try {
    await NotificationService.initialize();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('Notifications init: $e');
  }

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  FlutterError.onError = (d) => debugPrint('Flutter error: ${d.exception}');
  PlatformDispatcher.instance.onError = (e, _) {
    debugPrint('Async error: $e');
    return true;
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => VehicleProvider()),
      ],
      child: const TrackrApp(),
    ),
  );
}

class TrackrApp extends StatelessWidget {
  const TrackrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, theme, _) => MaterialApp.router(
        title: 'Trackr',
        debugShowCheckedModeBanner: false,
        theme: PremiumThemes.buildLightTheme(),
        darkTheme: PremiumThemes.buildDarkTheme(),
        themeMode: theme.themeMode,
        routerConfig: appRouter,
        builder: (context, child) {
          // Apply mutable PremiumColors to match the resolved theme before
          // any widget in the subtree reads PremiumColors.* or PremiumTextStyles.*
          PremiumColors.apply(Theme.of(context).brightness == Brightness.dark);
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.0)),
            child: child!,
          );
        },
      ),
    );
  }
}
