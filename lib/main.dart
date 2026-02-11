import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/book_view_model.dart';
import 'views/home_screen.dart';

// This is the entry point of the Flutter application.
// It sets up the app with the necessary providers and routing.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Providing the BookViewModel to the entire app using Provider.
      // This allows all widgets to access and modify the book data.
      create: (context) => BookViewModel(),
      child: MaterialApp(
        title: 'Book Library App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        // Setting the HomeScreen as the initial screen of the app.
        home: const HomeScreen(),
      ),
    );
  }
}
