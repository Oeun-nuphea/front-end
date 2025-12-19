import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Import Providers
import 'providers/cart_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/product_provider.dart'; // Ensure this file exists

// Import Screens
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

// --- DESIGN SYSTEM COLORS ---
class AppColors {
  static const Color primary = Color(0xFFF4F425); // Neon Yellow
  static const Color backgroundLight = Color(0xFFF8F8F5); // Off-white
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textMain = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF64748B); // Slate 500
}

void main() async {
  // Required for Firebase & standard Flutter initialization
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    DevicePreview(
      enabled: !kReleaseMode, // Only enabled in debug mode
      builder: (context) => MultiProvider(
        providers: [
          // Authentication State
          ChangeNotifierProvider(create: (_) => AuthProvider()),

          // Product Catalog (Fetched immediately on startup)
          ChangeNotifierProvider(
            create: (_) => ProductProvider()..loadProducts(),
          ),

          // User Interaction Providers
          ChangeNotifierProvider(create: (_) => CartProvider()),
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
    // Consumer rebuilds the app flow when the user logs in or out
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return MaterialApp(
          // Device Preview Config
          useInheritedMediaQuery: true,
          locale: DevicePreview.locale(context),
          builder: DevicePreview.appBuilder,

          debugShowCheckedModeBanner: false,
          title: 'Artisanal Shop',

          // --- GLOBAL THEME CONFIGURATION ---
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.backgroundLight,

            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              primary: AppColors.primary,
              surface: AppColors.surfaceLight,
              onSurface: AppColors.textMain,
            ),

            // Style for Search Bars and Inputs
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: AppColors.surfaceLight,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(
                  color: Color(0xFFF1F5F9),
                  width: 1,
                ),
              ),
              hintStyle: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),

            // Typography
            textTheme: const TextTheme(
              displayLarge: TextStyle(
                color: AppColors.textMain,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.5,
              ),
              bodyMedium: TextStyle(color: AppColors.textMain),
            ),

            // App Bar Styling
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: AppColors.textMain,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
              iconTheme: IconThemeData(color: AppColors.textMain, size: 24),
            ),
          ),

          // --- AUTH-BASED ROUTING ---
          // If authProvider.loggedIn is true, go to Home. Otherwise, go to Login.
          // --- AUTH-BASED ROUTING ---
          home: authProvider.loggedIn
              ? Builder(
                  builder: (context) {
                    // Trigger the fetch once the user is confirmed logged in
                    // Use Future.microtask to avoid calling notifyListeners during build
                    Future.microtask(
                      () => Provider.of<FavoriteProvider>(
                        context,
                        listen: false,
                      ).fetchFavorites(),
                    );
                    return const HomeScreen();
                  },
                )
              : const LoginScreen(),
        );
      },
    );
  }
}
