import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

// 1. EXACT COLORS FROM YOUR HTML/TAILWIND CONFIG
class AppColors {
  static const Color primary = Color(0xFFF4F425); // "primary": "#f4f425"
  static const Color backgroundLight = Color(0xFFF8F8F5); // "background-light": "#f8f8f5"
  static const Color surfaceLight = Color(0xFFFFFFFF); // "surface-light": "#ffffff"
  static const Color textMain = Color(0xFF0F172A); // text-slate-900
  static const Color textSecondary = Color(0xFF64748B); // text-slate-500
}

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return MaterialApp(
          useInheritedMediaQuery: true,
          locale: DevicePreview.locale(context),
          builder: DevicePreview.appBuilder,
          debugShowCheckedModeBanner: false,
          title: 'Clothes Shop',
          
          // 2. THEME DATA MATCHING HTML GEOMETRY
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.backgroundLight,
            
            // Using system font but applying the tracking/weight from HTML
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              primary: AppColors.primary,
              surface: AppColors.surfaceLight,
              onSurface: AppColors.textMain,
            ),

            // Style for Search Bar matching 'rounded-full'
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: AppColors.surfaceLight,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999), // Matches 'rounded-full'
                borderSide: BorderSide.none,
              ),
              hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),

            // Style for 'Discover' Header
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: AppColors.textMain,
                fontSize: 32,
                fontWeight: FontWeight.w800, // Matching 'font-bold tracking-tight'
                letterSpacing: -1,
              ),
              iconTheme: IconThemeData(color: AppColors.textMain, size: 28),
            ),
          ),
          
          home: authProvider.loggedIn
              ? const HomeScreen()
              : const LoginScreen(),
        );
      },
    );
  }
}