abstract final class Routes {
  static const home = '/';

  // Auth Routes
  static const login = '/login';
  static const pinSetup = '/pin-setup';

  // Book Routes
  static const String books = '/books';
  static const String createBook = '/books/create';
  static const String bookDetail = '/books/:bookId';
  static const String editBook = '/books/:bookId/edit';

  // Categories
  static const String categories = '/categories';

  // Contacts
  static const String contacts = '/contacts';

  // Transactions
  static const String transactions = '/transactions';

  // Export
  static const String report = '/report';

  static String bookById(String bookId, [String? bookName]) =>
      bookName == null ? '$books/$bookId' : '$books/$bookId?bookName=$bookName';

  // Settings
  static const String settings = '/settings';
}
