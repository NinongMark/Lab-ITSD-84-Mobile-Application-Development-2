// =============================================================================
// EXPENSE FORM DIALOG - Add/Edit Expense Form
// =============================================================================
// This file provides a modal bottom sheet form for adding or editing expenses.
// It handles user input validation and returns the data to the caller.
// 
// CONNECTIONS:
// - Imports: expense.dart (model), expense_category.dart (enum)
// - Uses: intl package for date formatting
// - Called by: home_screen.dart (_addExpense, _editExpense methods)
// - Returns: Map with expense data (title, amount, category, date, note)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

/// EXPENSE FORM DIALOG - Input Form
/// 
/// PURPOSE: Collects expense data from user via a modal bottom sheet
/// 
/// CONNECTIONS:
/// - Called from: home_screen.dart when user taps FAB or edit button
/// - Returns data to: home_screen.dart (_addExpense, _editExpense methods)
/// 
/// HOW IT WORKS:
/// 1. Static show() method displays modal bottom sheet
/// 2. User fills in: title, amount, category, date, note
/// 3. On submit: validates input and returns Map<String, dynamic>
/// 4. If editing: pre-fills form with existing expense data
class ExpenseFormDialog extends StatefulWidget {
  /// Optional expense - if provided, form is in edit mode
  final Expense? expense;

  const ExpenseFormDialog({super.key, this.expense});

  /// Show the dialog as a modal bottom sheet
  /// 
  /// HOW IT WORKS:
  /// 1. Displays bottom sheet with form
  /// 2. Returns Map when user saves, null when cancelled
  /// 3. Accepts optional Expense for edit mode
  /// 
  /// CONNECTED TO: home_screen.dart (_addExpense, _editExpense)
  static Future<Map<String, dynamic>?> show(BuildContext context, {Expense? expense}) {
    return showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExpenseFormDialog(expense: expense),
    );
  }

  @override
  State<ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  ExpenseCategory? _selectedCategory;
  late DateTime _selectedDate;
  String? _titleError;
  String? _amountError;
  String? _categoryError;
  bool _isSubmitting = false;

  // Category colors
  final Map<ExpenseCategory, Color> _categoryColors = {
    ExpenseCategory.foodAndDining: Colors.orange,
    ExpenseCategory.transportation: Colors.blue,
    ExpenseCategory.shopping: Colors.pink,
    ExpenseCategory.entertainment: Colors.purple,
    ExpenseCategory.billsAndUtilities: Colors.amber,
    ExpenseCategory.health: Colors.green,
    ExpenseCategory.other: Colors.grey,
  };

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.expense?.title ?? '');
    _amountController = TextEditingController(
      text: widget.expense?.amount.toStringAsFixed(2) ?? '',
    );
    _noteController = TextEditingController(text: widget.expense?.note ?? '');
    _selectedCategory = widget.expense?.category;
    _selectedDate = widget.expense?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool _validate() {
    bool isValid = true;

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Title cannot be empty');
      isValid = false;
    } else {
      setState(() => _titleError = null);
    }

    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      setState(() => _amountError = 'Amount is required');
      isValid = false;
    } else {
      final amount = double.tryParse(amountText);
      if (amount == null) {
        setState(() => _amountError = 'Please enter a valid number');
        isValid = false;
      } else if (amount <= 0) {
        setState(() => _amountError = 'Amount must be greater than zero');
        isValid = false;
      } else {
        setState(() => _amountError = null);
      }
    }

    if (_selectedCategory == null) {
      setState(() => _categoryError = 'Please select a category');
      isValid = false;
    } else {
      setState(() => _categoryError = null);
    }

    return isValid;
  }

  void _submit() {
    if (!_validate()) return;

    setState(() => _isSubmitting = true);

    final result = <String, dynamic>{
      'title': _titleController.text.trim(),
      'amount': double.parse(_amountController.text.trim()),
      'category': _selectedCategory,
      'date': _selectedDate,
      'note': _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    };
    
    if (widget.expense != null) {
      result['id'] = widget.expense!.id;
    }
    
    Navigator.of(context).pop(result);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: _selectedCategory != null 
                  ? _categoryColors[_selectedCategory] 
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    
    final primaryColor = _selectedCategory != null 
        ? _categoryColors[_selectedCategory]! 
        : Theme.of(context).colorScheme.primary;

    return Container(
      margin: EdgeInsets.only(bottom: bottomPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Title
                Text(
                  isEditing ? 'Edit Expense' : 'Add New Expense',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  isEditing 
                      ? 'Update your expense details below'
                      : 'Fill in the details of your new expense',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Title field
                _buildModernTextField(
                  controller: _titleController,
                  label: 'Title',
                  hint: 'Enter expense title',
                  errorText: _titleError,
                  icon: Icons.title,
                  primaryColor: primaryColor,
                  onChanged: (_) => setState(() => _titleError = null),
                ),
                const SizedBox(height: 16),

                // Amount field
                _buildModernTextField(
                  controller: _amountController,
                  label: 'Amount',
                  hint: 'Enter amount',
                  errorText: _amountError,
                  icon: Icons.attach_money,
                  primaryColor: primaryColor,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  onChanged: (_) => setState(() => _amountError = null),
                ),
                const SizedBox(height: 16),

                // Category selection
                Text(
                  'Category',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _buildCategoryGrid(primaryColor),
                if (_categoryError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _categoryError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Date picker
                _buildDatePicker(primaryColor),
                const SizedBox(height: 16),

                // Note field
                _buildModernTextField(
                  controller: _noteController,
                  label: 'Note (optional)',
                  hint: 'Add a note',
                  errorText: null,
                  icon: Icons.note,
                  primaryColor: primaryColor,
                  maxLines: 2,
                ),
                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2, 
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                isEditing ? 'Update Expense' : 'Add Expense',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? errorText,
    required IconData icon,
    required Color primaryColor,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: Icon(icon, color: primaryColor),
            filled: true,
            fillColor: primaryColor.withValues(alpha: 0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null 
                    ? Theme.of(context).colorScheme.error 
                    : primaryColor.withValues(alpha: 0.3),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: primaryColor.withValues(alpha: 0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(Color primaryColor) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: ExpenseCategory.all.length,
      itemBuilder: (context, index) {
        final category = ExpenseCategory.all[index];
        final isSelected = _selectedCategory == category;
        final color = _categoryColors[category]!;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedCategory = category;
              _categoryError = null;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected 
                  ? color.withValues(alpha: 0.15)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : Colors.transparent,
                width: 2,
              ),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ] : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  category.icon,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  category.label.split(' ').first,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? color : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDatePicker(Color primaryColor) {
    final dateFormat = DateFormat('EEE, MMM d, yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: primaryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: primaryColor),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    dateFormat.format(_selectedDate),
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: primaryColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

