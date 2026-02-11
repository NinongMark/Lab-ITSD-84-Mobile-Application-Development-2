// This class defines the structure of a book in our personal library system.
// By creating this model, we ensure consistency in how book information is stored and accessed throughout the app.
// Each book has a title for identification, author for attribution, publication year for context, and a read status to track reading progress.
class BookModel {
  String title;
  String author;
  int yearPublished;
  bool isRead;

  // The constructor requires title, author, and year to ensure complete book entries,
  // while read status defaults to false since most books start as unread.
  BookModel({
    required this.title,
    required this.author,
    required this.yearPublished,
    this.isRead = false,
  });

  // This method transforms the book object into a map format, which is essential for data persistence.
  // Maps are flexible and can be easily converted to JSON for storage or API communication.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'yearPublished': yearPublished,
      'isRead': isRead,
    };
  }

  // This factory constructor allows us to recreate a BookModel from stored data.
  // It's particularly useful when loading books from a database or receiving data from an API,
  // ensuring type safety and proper initialization.
  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      title: map['title'],
      author: map['author'],
      yearPublished: map['yearPublished'],
      isRead: map['isRead'] ?? false,
    );
  }
}
