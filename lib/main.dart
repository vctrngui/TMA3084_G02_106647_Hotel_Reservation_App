import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:material_ui/material_ui.dart';
import 'auth_gate.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;

const _appCheckRecaptchaSiteKey = String.fromEnvironment(
  'APP_CHECK_RECAPTCHA_SITE_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (kIsWeb && !kDebugMode && _appCheckRecaptchaSiteKey.isEmpty) {
    throw StateError(
      'Set APP_CHECK_RECAPTCHA_SITE_KEY when building the web app.',
    );
  }
  await FirebaseAppCheck.instance.activate(
    providerWeb: kDebugMode
        ? WebDebugProvider()
        : ReCaptchaV3Provider(_appCheckRecaptchaSiteKey),
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleDeviceCheckProvider(),
  );
  runApp(const HotelApp());
}

/// Palette: blush pink + sage green, charcoal text.
class AppColors {
  static const blush = Color(0xFFFBE9EE); // light pink (page background)
  static const pink = Color(0xFFF4C9D6); // pink accent / borders
  static const sage = Color(0xFF6B8F7B); // sage green (primary)
  static const sageLight = Color(0xFFE3EDE6);
  static const charcoal = Color(0xFF2E3338);
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    // VISUAL CHANGE 1: minimalist theme. Flat surfaces, thin borders,
    // blush page background, sage primary colour, charcoal text.
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.sage).copyWith(
      primary: AppColors.sage,
      onPrimary: Colors.white,
      secondaryContainer: AppColors.pink,
      onSecondaryContainer: AppColors.charcoal,
      primaryContainer: AppColors.sageLight,
      onPrimaryContainer: AppColors.charcoal,
      onSurface: AppColors.charcoal,
    );
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c, width: w),
        );

    return MaterialApp(
      title: 'Hotel Reservation',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AppColors.blush,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: AppColors.blush,
          foregroundColor: AppColors.charcoal,
          titleTextStyle: TextStyle(
            color: AppColors.charcoal,
            fontSize: 22,
            fontWeight: FontWeight.w300,
            letterSpacing: 0.5,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: border(AppColors.pink),
          enabledBorder: border(AppColors.pink),
          focusedBorder: border(AppColors.sage, 1.5),
        ),
      ),
      home: const AuthGate(),
    );
  }
}
