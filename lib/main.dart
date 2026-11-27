import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/donation_controller.dart';
import 'controllers/notification_controller.dart';
import 'controllers/request_controller.dart';
import 'controllers/charity_controller.dart';
import 'controllers/admin_controller.dart';
import 'controllers/chat_controller.dart';
import 'firebase_options.dart';
import 'views/splash/splash_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase backend (replaces the former ASP.NET Core API). The options in
  // firebase_options.dart are placeholders until a real Firebase project is
  // configured; if initialisation fails the app still starts and the
  // controllers report the Firebase error when they are used.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialisation failed (configure firebase_options.dart): $e');
  }
  runApp(const CharityPlatformApp());
}

class CharityPlatformApp extends StatelessWidget {
  const CharityPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => DonationController()),
        ChangeNotifierProvider(create: (_) => RequestController()),
        ChangeNotifierProvider(create: (_) => CharityController()),
        ChangeNotifierProvider(create: (_) => AdminController()),
        ChangeNotifierProvider(create: (_) => NotificationController()),
        ChangeNotifierProvider(create: (_) => ChatController()),
      ],
      child: MaterialApp(
        title: 'منصة الخير للتبرع وتبادل الفائض',
        debugShowCheckedModeBanner: false,
        // RTL & Arabic Localization
        locale: const Locale('ar', 'SA'),
        supportedLocales: const [
          Locale('ar', 'SA'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // Custom Rich Themes
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const SplashView(),
      ),
    );
  }
}
