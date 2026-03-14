// =============================================================================
// EXPENSE MODEL - Data Structure
// =============================================================================
// This file defines the data structure for an expense record.
// It represents a single expense entry in the app.
// 
// CONNECTIONS:
// - Imports: expense_category.dart (category enum), uuid package (for IDs)
// - Used by: expense_viewmodel.dart (Firestore operations), home_screen.dart (UI)
// - Stored in: Firebase Firestore 'expenses' collection
// =============================================================================

import 'package:uuid/uuid.dart';
import 'expense_category.dart';

/// EXPENSE MODEL - Data Class
/// 
/// PURPOSE: Represents a single expense transaction
/// 
/// CONNECTIONS:
/// - Uses: ExpenseCategory enum for categorization
/// - Used by: ExpenseViewModel for Firestore CRUD operations
/// - Displayed in: HomeScreen expense cards
/// 
/// HOW IT WORKS:
/// 1. Data class with properties: id, title, amount, category, date, note
/// 2. Generates unique ID using UUID if not provided
/// 3. Provides copyWith() for immutable updates
/// 4. Overrides equality based on ID only
class Expense {
  /// Unique identifier for the expense (Firestore document ID)
  final String id;

  /// Title/description of the expense (e.g., "Lunch at McDonald's")
  final String title;

  /// Amount of the expense in currency
  final double amount;

  /// Category of the expense (enum)
  final ExpenseCategory category;

  /// Date when the expense was incurred
  final DateTime date;

  /// Optional note for additional details
  final String? note;

  /// Constructor for creating an Expense
  /// 
  /// HOW IT WORKS:
  /// - If no ID provided, generates UUID v4
  /// - If no date provided, uses current DateTime
  Expense({
    String? id,
    required this.title,
    required this.amount,
    required this.category,
    DateTime? date,
    this.note,
  })  : id = id ?? const Uuid().v4(),  // Generate unique ID if not provided
        date = date ?? DateTime.now();   // Default to current date

  /// Creates a copy of this Expense with the given fields replaced
  /// 
  /// HOW IT WORKS: Useful for updating expenses while preserving unchanged fields
  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  @override
  String toString() {
    return 'Expense(id: $id, title: $title, amount: $amount, category: ${category.label}, date: $date)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Expense && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
