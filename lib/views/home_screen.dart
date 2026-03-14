import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/book_view_model.dart';
import '../models/book_model.dart';
import 'add_edit_book_dialog.dart';

//This screen displays the main interface of the book library app.
//It shows a list of books and provides options to add, edit, or delete books.
//The UI is built using Flutter's Material Design components for a clean look.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //Accessing the BookViewModel to get the list of books and manage state.
    final bookViewModel = Provider.of<BookViewModel>(context);

    return Scaffold(
      //App bar with the title of the app.
      appBar: AppBar(
        title: const Text('Book Library'),
      ),
      //Body contains a list view that displays each book as a list tile.
      body: ListView.builder(
        itemCount: bookViewModel.books.length,
        itemBuilder: (context, index) {
          final book = bookViewModel.books[index];
          return ListTile(
            //Displaying the book title as the main text.
            title: Text(book.title),
            //Subtitle shows author and read status for quick identification.
            subtitle: Text('${book.author} - ${book.isRead ? 'Read' : 'Unread'}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                //Edit button to modify the book's details.
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    _showAddEditDialog(context, bookViewModel, index: index, book: book);
                  },
                ),
                //Delete button to remove the book from the library.
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    _showDeleteConfirmationDialog(context, bookViewModel, index);
                  },
                ),
              ],
            ),
          );
        },
      ),
      //Floating action button for adding new books to the library.
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddEditDialog(context, bookViewModel);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  //Helper method to display the dialog for adding or editing a book.
  //It passes the necessary data to the dialog widget.
  void _showAddEditDialog(BuildContext context, BookViewModel bookViewModel, {int? index, BookModel? book}) {
    showDialog(
      context: context,
      builder: (context) => AddEditBookDialog(
        bookViewModel: bookViewModel,
        index: index,
        book: book,
      ),
    );
  }

  //Helper method to show a confirmation dialog before deleting a book.
  //It asks the user to confirm or cancel the deletion.
  void _showDeleteConfirmationDialog(BuildContext context, BookViewModel bookViewModel, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: const Text('Are you sure you want to delete this book?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              bookViewModel.deleteBook(index);
              Navigator.of(context).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}