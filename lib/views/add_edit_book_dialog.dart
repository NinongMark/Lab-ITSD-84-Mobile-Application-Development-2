import 'package:flutter/material.dart';
import '../viewmodels/book_view_model.dart';
import '../models/book_model.dart';

//This dialog widget allows users to add a new book or edit an existing one.
//It provides form fields for entering book details and validates the input.
//The dialog communicates with the BookViewModel to save changes.
class AddEditBookDialog extends StatefulWidget {
  final BookViewModel bookViewModel;
  final int? index;
  final BookModel? book;

  const AddEditBookDialog({super.key, required this.bookViewModel, this.index, this.book});

  @override
  AddEditBookDialogState createState() => AddEditBookDialogState();
}

class AddEditBookDialogState extends State<AddEditBookDialog> {
  //Form key to manage validation of the input fields.
  final _formKey = GlobalKey<FormState>();
  //Controllers to manage the text input for each field.
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _yearPublishedController;
  //Variable to track the read status of the book.
  late bool _isRead;

  @override
  void initState() {
    super.initState();
    //Initialize controllers with existing book data if editing, or empty if adding.
    _titleController = TextEditingController(text: widget.book?.title ?? '');
    _authorController = TextEditingController(text: widget.book?.author ?? '');
    _yearPublishedController = TextEditingController(text: widget.book?.yearPublished.toString() ?? '');
    _isRead = widget.book?.isRead ?? false;
  }

  @override
  void dispose() {
    //Clean up controllers to prevent memory leaks.
    _titleController.dispose();
    _authorController.dispose();
    _yearPublishedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      //Dynamic title based on whether we're adding or editing.
      title: Text(
        widget.book == null ? 'Add Book' : 'Edit Book',
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Text field for book title with validation.
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                prefixIcon: Icon(Icons.book, color: Theme.of(context).colorScheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            //Text field for book author with validation.
            TextFormField(
              controller: _authorController,
              decoration: InputDecoration(
                labelText: 'Author',
                prefixIcon: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an author';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            //Text field for year published with number keyboard and validation.
            TextFormField(
              controller: _yearPublishedController,
              decoration: InputDecoration(
                labelText: 'Year Published',
                prefixIcon: Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the year published';
                }
                final year = int.tryParse(value);
                if (year == null) {
                  return 'Please enter a valid year';
                }
                if (year >= 2027) {
                  return 'Year must be before 2027';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            //Checkbox to mark the book as read or unread.
            CheckboxListTile(
              title: const Text('Read'),
              value: _isRead,
              activeColor: Theme.of(context).colorScheme.primary,
              onChanged: (value) {
                setState(() {
                  _isRead = value ?? false;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        //Cancel button to close the dialog without saving.
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            'Cancel',
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
        //Save button to validate and save the book data.
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              //Create a new BookModel with the entered data.
              final book = BookModel(
                title: _titleController.text,
                author: _authorController.text,
                yearPublished: int.parse(_yearPublishedController.text),
                isRead: _isRead,
              );
              //Add or update the book in the ViewModel based on the operation.
              if (widget.book == null) {
                widget.bookViewModel.addBook(book);
              } else {
                widget.bookViewModel.updateBook(widget.index!, book);
              }
              //Close the dialog after saving.
              Navigator.of(context).pop();
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
