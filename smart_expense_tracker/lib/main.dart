// =============================================================================
// SMART EXPENSE TRACKER - Main Entry Point
// =============================================================================
// This file is the entry point of the Flutter application.
// It initializes Firebase services and sets up the app with Provider state management.
// 
// CONNECTIONS:
// - Imports: expense_viewmodel.dart (business logic), home_screen.dart (UI)
// - Uses: Firebase Core, Firebase Analytics, Provider package
// - Entry Point: void main() calls runApp() which launches SmartExpenseTrackerApp
// =============================================================================

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:provider/provider.dart';
import 'viewmodels/expense_viewmodel.dart';
import 'views/home_screen.dart';

/// Firebase Analytics instance - tracks user interactions and app events
/// Connected to: Firebase Console for analytics dashboard
FirebaseAnalytics analytics = FirebaseAnalytics.instance;

/// MAIN ENTRY POINT
/// This is where the app starts executing.
/// How it works:
/// 1. ensureInitialized() - Ensures Flutter binding is ready before async operations
/// 2. Firebase.initializeApp() - Connects to Firebase using google-services.json
/// 3. Analytics setup - Enables tracking and logs app_open event
/// 4. runApp() - Launches the main application widget
void main() async {
  // Required for async Firebase operations before runApp
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase - uses google-services.json automatically
  // Connected to: android/app/google-services.json (contains Firebase project config)
  await Firebase.initializeApp();
  
  // Set analytics collection enabled - allows Firebase to collect usage data
  await analytics.setAnalyticsCollectionEnabled(true);
  
  // Log app open event - tracks when users open the app
  // Connected to: Firebase Analytics dashboard
  await analytics.logAppOpen();
  
  // Launch the main app widget
  runApp(const SmartExpenseTrackerApp());
}

/// MAIN APPLICATION WIDGET
/// Root widget of the entire app using Material Design 3.
/// 
/// CONNECTIONS:
/// - Uses: ChangeNotifierProvider - makes ExpenseViewModel available to all widgets
/// - Uses: MaterialApp - Material Design shell with theme configuration
/// - Uses: HomeScreen - the main screen displayed after launch
/// 
/// HOW IT WORKS:
/// 1. ChangeNotifierProvider wraps the entire app
///    - Creates ExpenseViewModel instance (business logic layer)
///    - Allows any widget to access view model via context.read() or context.watch()
/// 2. MaterialApp provides:
///    - Theme configuration (colors, shapes, typography)
///    - Navigation structure
///    - HomeScreen as the starting screen
class SmartExpenseTrackerApp extends StatelessWidget {
  const SmartExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider - provides state management across the app
    // Connected to: expense_viewmodel.dart (ExpenseViewModel class)
    // Purpose: Makes expense data accessible to all descendant widgets
    return ChangeNotifierProvider(
      create: (_) => ExpenseViewModel(),
      
      child: MaterialApp(
        title: 'Smart Expense Tracker',
        debugShowCheckedModeBanner: false, // Hides debug banner in development
        
        // Theme configuration using Material Design 3
        theme: ThemeData(
          // Material Design 3 color scheme - generates colors from seed color
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF673AB7), // Deep Purple primary color
            brightness: Brightness.light,
          ),
          useMaterial3: true, // Enable Material 3 features
          
          // AppBar styling
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          
          // Card component styling
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          
          // Text input field styling
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          
          // FAB (Floating Action Button) styling
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: const Color(0xFF673AB7),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        
        // HomeScreen - the main screen users see when app opens
        // Connected to: lib/views/home_screen.dart
        home: const HomeScreen(),
      ),
    );
  }
}

