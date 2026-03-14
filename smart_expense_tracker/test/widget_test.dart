import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:smart_expense_tracker/main.dart';

void main() {
  setUpAll(() async {
    // Initialize Firebase for testing
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "test-api-key",
        appId: "test-app-id",
        messagingSenderId: "test-sender-id",
        projectId: "smart-expense-tracker-test",
        storageBucket: "test-bucket",
      ),
    );
  });

  testWidgets('App loads and shows title', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Smart Expense'), findsOneWidget);
  });
}
