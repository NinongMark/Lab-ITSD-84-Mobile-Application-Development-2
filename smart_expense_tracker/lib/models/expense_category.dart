// =============================================================================
// EXPENSE CATEGORY - Category Enum
// =============================================================================
// This file defines the categories for organizing expenses.
// Each category has a label and an icon (emoji) for visual representation.
// 
// CONNECTIONS:
// - Used by: expense.dart (Expense model), expense_viewmodel.dart (filtering)
// - Displayed in: home_screen.dart (filter chips), expense_form_dialog.dart (grid)
// =============================================================================

/// Enum representing expense categories
/// 
/// PURPOSE: Defines all available categories for organizing expenses
/// 
/// CONNECTIONS:
/// - Used by: Expense model (category property)
/// - Used by: ExpenseViewModel (filtering, calculations)
/// - Displayed in: HomeScreen (filter chips), ExpenseFormDialog (category grid)
/// 
/// HOW IT WORKS:
/// 1. Each enum value has a label (display name) and icon (emoji)
/// 2. 'all' getter returns list of all categories for iteration
/// 3. Categories are used for filtering and grouping expenses
enum ExpenseCategory {
  /// Food
  foodAndDining('Food & Dining', '🍔'),
  
  /// Transportation
  transportation('Transportation', '🚗'),
  
  /// Shopping
  shopping('Shopping', '🛍️'),
  
  /// Entertainment
  entertainment('Entertainment', '🎬'),
  
  /// Bills & Utilities
  billsAndUtilities('Bills & Utilities', '💡'),
  
  /// Health
  health('Health', '💊'),
  
  /// Others
  other('Other', '📦');

  /// Display label for the category
  final String label;
  
  /// Emoji icon for the category
  final String icon;

  /// Constructor for enum with label and icon
  const ExpenseCategory(this.label, this.icon);

  /// Get all categories as a list
  /// 
  /// HOW IT WORKS: Returns all enum values for iteration in UI
  static List<ExpenseCategory> get all => ExpenseCategory.values;
}
