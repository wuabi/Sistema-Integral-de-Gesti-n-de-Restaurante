import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/principal_screen.dart';
import 'utils/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const BrasaOroApp());
}

class BrasaOroApp extends StatelessWidget {
  const BrasaOroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BRASA & ORO',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.charcoal900,
        colorScheme: ColorScheme.dark(
          primary: AppColors.gold500,
          secondary: AppColors.gold400,
          surface: AppColors.charcoal800,
          onPrimary: AppColors.charcoal950,
          onSurface: AppColors.white,
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.charcoal700,
          contentTextStyle: TextStyle(color: AppColors.white, fontSize: 14),
          actionTextColor: AppColors.gold300,
          disabledActionTextColor: AppColors.textSecondary,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.charcoal950,
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          hintStyle: const TextStyle(color: Color(0xFF75685D)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.gold500, width: 1.5),
          ),
        ),
      ),
      home: const PrincipalScreen(),
    );
  }
}
