// =============================================================================
// EXPENSE VIEWMODEL - Business Logic Layer
// =============================================================================
// This file contains the business logic for managing expense data.
// It acts as a bridge between the UI (views) and the database (Firestore).
// 
// CONNECTIONS:
// - Imports: expense.dart (model), expense_category.dart (enum)
// - Uses: Firebase Firestore for database, Firebase Analytics for tracking
// - Used by: home_screen.dart (via Provider), expense_form_dialog.dart
// - State Management: ChangeNotifier (part of Provider package)
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

/// VIEWMODEL - Business Logic Layer
/// 
/// PURPOSE: Manages all expense-related operations and state
/// 
/// CONNECTIONS:
/// - Connected to Firestore database (cloud_firestore package)
/// - Connected to UI via Provider (ChangeNotifierProvider in main.dart)
/// - Connected to Expense model (lib/models/expense.dart)
/// - Connected to ExpenseCategory enum (lib/models/expense_category.dart)
/// 
/// HOW IT WORKS:
/// 1. Extends ChangeNotifier - allows UI to react to state changes
/// 2. Uses Firestore for CRUD operations (Create, Read, Update, Delete)
/// 3. Provides computed properties for filtering and calculations
/// 4. Notifies UI whenever data changes via notifyListeners()
/// 
/// MAIN FUNCTIONS:
/// - Stream-based real-time data from Firestore
/// - CRUD operations (add, update, delete expenses)
/// - Filtering by category
/// - Calculations (totals, counts, category breakdowns)
/// - Analytics tracking for user actions
class ExpenseViewModel extends ChangeNotifier {
  // ===========================================================================
  // PRIVATE PROPERTIES
  // ===========================================================================
  
  /// Firestore instance - connection to Firebase Cloud Firestore database
  /// Connected to: Firebase Console > Firestore Database
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Currently selected category for filtering (null means show all)
  /// Used by: home_screen.dart for category filtering
  ExpenseCategory? _selectedCategory;

  /// Loading state - true when async operations are in progress
  bool _isLoading = false;

  /// Error message - stores error info from failed operations
  String? _errorMessage;

  // ===========================================================================
  // PUBLIC GETTERS
  // ===========================================================================
  
  /// Returns current loading state
  /// Used by: UI to show loading indicators
  bool get isLoading => _isLoading;

  /// Returns error message if any operation failed
  /// Used by: UI to display error messages
  String? get errorMessage => _errorMessage;

  /// Returns currently selected category for filtering
  /// Used by: home_screen.dart to show filtered expenses
  ExpenseCategory? get selectedCategory => _selectedCategory;

  // ===========================================================================
  // REAL-TIME DATA STREAM
  // ===========================================================================
  
  /// Get all expenses as a stream from Firestore
  /// 
  /// HOW IT WORKS:
  /// 1. Firestore.snapshots() returns a Stream that emits real-time updates
  /// 2. When data changes in Firestore, the stream automatically updates
  /// 3. Maps Firestore documents to Expense model objects
  /// 
  /// CONNECTED TO: Firestore 'expenses' collection
  /// USED BY: StreamBuilder in home_screen.dart
  Stream<List<Expense>> get expensesStream {
    return _firestore.collection('expenses').snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return Expense(
            id: doc.id,  // Document ID from Firestore
            title: data['title'] ?? '',
            amount: (data['amount'] ?? 0).toDouble(),
            category: _stringToCategory(data['category']),
            date: data['date'] != null 
                ? (data['date'] as Timestamp).toDate() 
                : DateTime.now(),
            note: data['note'],
          );
        }).toList();
      },
    );
  }

  // ===========================================================================
  // FILTERING & CALCULATION METHODS
  // ===========================================================================
  
  /// Get filtered expenses based on selected category
  /// 
  /// HOW IT WORKS:
  /// 1. If no category selected (_selectedCategory is null), return all expenses
  /// 2. Otherwise, filter expenses to only include selected category
  /// 
  /// CONNECTED TO: _selectedCategory property
  /// USED BY: home_screen.dart to display filtered list
  List<Expense> getFilteredExpenses(List<Expense> expenses) {
    if (_selectedCategory == null) {
      return expenses;
    }
    return expenses
        .where((expense) => expense.category == _selectedCategory)
        .toList();
  }

  /// Calculate total amount of all expenses
  /// 
  /// HOW IT WORKS: Uses fold() to sum all expense amounts
  /// USED BY: home_screen.dart to display total expenses
  double getTotalExpenses(List<Expense> expenses) {
    return expenses.fold(0.0, (total, expense) => total + expense.amount);
  }

  /// Calculate total amount of filtered expenses only
  /// 
  /// HOW IT WORKS: Filters first, then calculates sum
  /// USED BY: home_screen.dart when category filter is active
  double getFilteredTotalExpenses(List<Expense> expenses) {
    return getFilteredExpenses(expenses).fold(0.0, (total, expense) => total + expense.amount);
  }

  /// Calculate spending breakdown by category
  /// 
  /// HOW IT WORKS:
  /// 1. Creates a map with all categories
  /// 2. For each category, sums expenses that match
  /// 
  /// USED BY: home_screen.dart to show category breakdown cards
  Map<ExpenseCategory, double> getCategoryTotals(List<Expense> expenses) {
    final Map<ExpenseCategory, double> totals = {};
    for (final category in ExpenseCategory.all) {
      totals[category] = expenses
          .where((expense) => expense.category == category)
          .fold(0.0, (total, expense) => total + expense.amount);
    }
    return totals;
  }

  /// Get total count of expenses
  int getExpenseCount(List<Expense> expenses) => expenses.length;

  // ===========================================================================
  // FILTER CONTROL METHODS
  // ===========================================================================
  
  /// Set the selected category for filtering
  /// 
  /// HOW IT WORKS:
  /// 1. Updates _selectedCategory
  /// 2. Calls notifyListeners() to trigger UI rebuild
  void setSelectedCategory(ExpenseCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Clear the category filter (show all)
  void clearFilter() {
    _selectedCategory = null;
    notifyListeners();
  }

  // ===========================================================================
  // CRUD OPERATIONS
  // ===========================================================================
  
  /// Add a new expense to Firestore
  /// 
  /// HOW IT WORKS:
  /// 1. Validates input (title not empty, amount > 0)
  /// 2. Sets loading state
  /// 3. Creates new document in 'expenses' collection
  /// 4. Logs analytics event
  /// 5. Notifies UI of changes
  /// 
  /// CONNECTED TO: Firestore 'expenses' collection
  /// RETURNS: null if successful, error message if validation fails
  Future<String?> addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
    String? note,
  }) async {
    // Validate title - must not be empty
    if (title.trim().isEmpty) {
      return 'Title cannot be empty';
    }

    // Validate amount - must be greater than zero
    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Add document to Firestore 'expenses' collection
      // Connected to: Firestore Database
      final docRef = await _firestore.collection('expenses').add({
        'title': title.trim(),
        'amount': amount,
        'category': category.name,
        'date': date ?? DateTime.now(),
        'note': note?.trim(),
      });

      // Log analytics event - tracks expense creation
      // Connected to: Firebase Analytics dashboard
      await FirebaseAnalytics.instance.logEvent(
        name: 'expense_added',
        parameters: {
          'expense_id': docRef.id,
          'amount': amount,
          'category': category.name,
        },
      );

      _isLoading = false;
      notifyListeners();
      return null;  // null = success
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return 'Failed to add expense: ${e.toString()}';
    }
  }

  /// Update an existing expense in Firestore
  /// 
  /// HOW IT WORKS:
  /// 1. Validates input
  /// 2. Updates document by ID in 'expenses' collection
  /// 3. Logs analytics event
  /// 4. Notifies UI of changes
  /// 
  /// CONNECTED TO: Firestore 'expenses' collection (by document ID)
  Future<String?> updateExpense({
    required String id,
    required String title,
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
    String? note,
  }) async {
    // Validate title
    if (title.trim().isEmpty) {
      return 'Title cannot be empty';
    }

    // Validate amount
    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Update document in Firestore - finds by document ID
      await _firestore.collection('expenses').doc(id).update({
        'title': title.trim(),
        'amount': amount,
        'category': category.name,
        'note': note?.trim(),
      });

      // Log analytics event
      await FirebaseAnalytics.instance.logEvent(
        name: 'expense_updated',
        parameters: {
          'expense_id': id,
          'amount': amount,
          'category': category.name,
        },
      );

      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return 'Failed to update expense: ${e.toString()}';
    }
  }

  /// Delete an expense from Firestore
  /// 
  /// HOW IT WORKS:
  /// 1. Deletes document by ID from 'expenses' collection
  /// 2. Logs analytics event
  /// 3. Notifies UI of changes
  /// 
  /// CONNECTED TO: Firestore 'expenses' collection (by document ID)
  /// RETURNS: true if successful, false if failed
  Future<bool> deleteExpense(String id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Delete document from Firestore
      await _firestore.collection('expenses').doc(id).delete();

      // Log analytics event
      await FirebaseAnalytics.instance.logEvent(
        name: 'expense_deleted',
        parameters: {
          'expense_id': id,
        },
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear all expenses from Firestore
  /// 
  /// HOW IT WORKS:
  /// 1. Fetches all documents from 'expenses' collection
  /// 2. Uses batch delete for efficiency
  /// 3. Commits batch operation
  /// 
  /// WARNING: This is a destructive operation!
  /// CONNECTED TO: Firestore 'expenses' collection
  Future<void> clearAllExpenses() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Get all expense documents
      final snapshot = await _firestore.collection('expenses').get();
      
      // Create batch operation for efficiency
      final batch = _firestore.batch();
      
      // Add delete operations for each document
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      
      // Execute batch delete
      await batch.commit();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ===========================================================================
  // VALIDATION METHODS
  // ===========================================================================
  
  /// Validate expense title
  String? validateTitle(String title) {
    if (title.trim().isEmpty) {
      return 'Title cannot be empty';
    }
    return null;
  }

  /// Validate expense amount
  String? validateAmount(double amount) {
    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }
    return null;
  }

  /// Validate expense category
  String? validateCategory(ExpenseCategory? category) {
    if (category == null) {
      return 'Please select a category';
    }
    return null;
  }

  // ===========================================================================
  // HELPER METHODS
  // ===========================================================================
  
  /// Helper: Convert string category name to ExpenseCategory enum
  /// 
  /// HOW IT WORKS:
  /// 1. Handles null values (returns 'other')
  /// 2. Tries to find matching enum value
  /// 3. Returns 'other' if no match found
  /// 
  /// USED BY: expensesStream when reading Firestore data
  ExpenseCategory _stringToCategory(String? categoryName) {
    if (categoryName == null) {
      return ExpenseCategory.other;
    }
    try {
      return ExpenseCategory.values.firstWhere(
        (c) => c.name == categoryName,
        orElse: () => ExpenseCategory.other,
      );
    } catch (e) {
      return ExpenseCategory.other;
    }
  }
}
