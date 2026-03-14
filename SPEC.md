# Smart Expense Tracker App - Specification Document

## 1. Project Overview

**Project Name:** smart_expense_tracker

**Core Functionality:** A mobile application that allows users to track daily expenses, categorize them, and monitor spending patterns with automatic total calculations and category-based filtering.

---

## 2. Technology Stack & Choices

- **Framework:** Flutter 3.38.1
- **Language:** Dart 3.10.0
- **State Management:** ChangeNotifier (Provider package)
- **Architecture Pattern:** MVVM (Model-View-ViewModel)
- **Local Storage:** In-memory list (for simplicity, can be extended to SQLite/Hive)
- **Key Dependencies:**
  - provider: ^6.1.2 (for state management)
  - intl: ^0.19.0 (for date/currency formatting)
  - uuid: ^4.5.1 (for unique IDs)

---

## 3. Feature List

### Core Features (CRUD)
1. **Add Expense** - Create new expense records with title, amount, category, and date
2. **View All Expenses** - Display list of all recorded expenses
3. **Edit Expense** - Modify existing expense records
4. **Delete Expense** - Remove expense records with confirmation dialog
5. **View Total Expenses** - Automatic calculation and display of total spending

### Advanced Features
6. **Category Filtering** - Filter expenses by category
7. **Category Totals** - View total spending per category
8. **Input Validation** - Prevent empty titles and invalid amounts
9. **Error Display** - Show validation errors via SnackBar

### Computed Logic (in ViewModel)
10. **Total Expenses Calculation** - Computed property in ViewModel
11. **Filtered Expenses** - Computed property based on selected category
12. **Category Totals Map** - Computed aggregation by category

---

## 4. UI/UX Design Direction

### Overall Visual Style
- Material Design 3 with modern, clean aesthetics
- Card-based layout for expense items
- Floating Action Button for adding new expenses

### Color Scheme
- Primary: Deep Purple (#673AB7)
- Secondary: Teal Accent (#64FFDA)
- Background: Light gray (#F5F5F5)
- Error: Red (#F44336)
- Success: Green (#4CAF50)

### Layout Approach
- Single page with:
  - AppBar with title and total expenses display
  - Category filter chips (horizontal scroll)
  - Scrollable list of expense cards
  - Floating Action Button for adding expenses
- Bottom Sheet / Dialog for add/edit operations

### Expense Categories
1. Food & Dining
2. Transportation
3. Shopping
4. Entertainment
5. Bills & Utilities
6. Health
7. Other

---

## 5. MVVM Architecture

### Models
- `Expense` - Data model for expense records
- `ExpenseCategory` - Enum for expense categories

### ViewModels
- `ExpenseViewModel` - Extends ChangeNotifier
  - Manages list of expenses
  - Provides computed properties (total, filtered list, category totals)
  - Handles CRUD operations
  - Implements validation logic

### Views
- `HomeScreen` - Main screen displaying expenses
- `ExpenseFormDialog` - Dialog for add/edit operations

---

## 6. Input Validation Rules

1. **Title Validation:**
   - Must not be empty
   - Must not be only whitespace
   - Error message: "Title cannot be empty"

2. **Amount Validation:**
   - Must be greater than 0
   - Must be a valid number
   - Error message: "Amount must be greater than zero"

3. **Category Validation:**
   - Must select a category
   - Error message: "Please select a category"
