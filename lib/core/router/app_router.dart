import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/pin_setup_screen.dart';
import '../../presentation/screens/books/book_dashboard_screen.dart';
import '../../presentation/screens/books/books_list_screen.dart';
import '../../presentation/screens/books/create_book_screen.dart';
import '../../presentation/screens/books/edit_book_screen.dart';
import '../../presentation/screens/categories/add_category_screen.dart';
import '../../presentation/screens/categories/categories_list_screen.dart';
import '../../presentation/screens/categories/edit_category_screen.dart';
import '../../presentation/screens/contacts/add_contact_screen.dart';
import '../../presentation/screens/contacts/contact_detail_screen.dart';
import '../../presentation/screens/contacts/contacts_list_screen.dart';
import '../../presentation/screens/contacts/edit_contact_screen.dart';
import '../../presentation/screens/home/book_shell.dart';
import '../../presentation/screens/home/home_shell.dart';
import '../../presentation/screens/payment_modes/add_payment_mode_screen.dart';
import '../../presentation/screens/payment_modes/edit_payment_mode_screen.dart';
import '../../presentation/screens/payment_modes/payment_modes_list_screen.dart';
import '../../presentation/screens/reports/export_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/transactions/add_transaction_screen.dart';
import '../../presentation/screens/transactions/edit_transaction_screen.dart';
import '../../presentation/screens/transactions/transaction_detail_screen.dart';
import '../../presentation/screens/transactions/transactions_list_screen.dart';

final _booksNavigatorKey = GlobalKey<NavigatorState>();
final _settingsNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static const String login = '/login';
  static const String pinSetup = '/pin-setup';
  static const String books = '/books';
  static const String createBook = '/books/create';
  static const String bookDetail = '/books/:bookId';
  static const String editBook = '/books/:bookId/edit';

  // Book context routes (when a book is selected)
  static const String bookHome = '/book/:bookId';
  static const String bookTransactions = '/book/:bookId/transactions';
  static const String bookCategories = '/book/:bookId/categories';
  static const String bookPaymentModes = '/book/:bookId/payment-modes';
  static const String bookContacts = '/book/:bookId/contacts';
  static const String bookReports = '/book/:bookId/reports';

  static const String settings = '/settings';

  static GoRouter createRouter({
    required AuthProvider authProvider,
    required bool isAuthenticated,
    required String? userId,
  }) {
    return GoRouter(
      debugLogDiagnostics: true,
      initialLocation: isAuthenticated ? books : login,
      redirect: (context, state) {
        final isLoginRoute = state.matchedLocation == login;

        if (!isAuthenticated && !isLoginRoute) {
          return login;
        }

        if (isAuthenticated && isLoginRoute) {
          return books;
        }

        return null;
      },
      routes: [
        // Auth routes
        GoRoute(path: login, builder: (context, state) => const LoginScreen()),
        GoRoute(
          path: pinSetup,
          builder: (context, state) => const PinSetupScreen(),
        ),

        // Home Shell
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return HomeShell(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              navigatorKey: _booksNavigatorKey,
              routes: [
                GoRoute(
                  path: books,
                  builder: (context, state) =>
                      BooksListScreen(userId: userId ?? ''),
                  routes: [
                    GoRoute(
                      path: 'create',
                      builder: (context, state) =>
                          CreateBookScreen(userId: userId ?? ''),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _settingsNavigatorKey,
              routes: [
                GoRoute(
                  path: settings,
                  builder: (context, state) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),

        // Book context with bottom navigation
        ShellRoute(
          builder: (context, state, child) {
            final bookId = state.pathParameters['bookId'] ?? '';
            final bookName = state.uri.queryParameters['bookName'] ?? '';
            return BookShell(bookId: bookId, bookName: bookName, child: child);
          },
          routes: [
            // Overview/Dashboard
            GoRoute(
              path: '/book/:bookId',
              pageBuilder: (context, state) {
                final bookId = state.pathParameters['bookId']!;
                final bookName = state.uri.queryParameters['bookName']!;
                return NoTransitionPage(
                  key: state.pageKey,
                  child: BookDashboardScreen(
                    bookId: bookId,
                    bookName: bookName,
                  ),
                );
              },
              routes: [
                GoRoute(
                  path: 'edit',
                  pageBuilder: (context, state) {
                    final bookId = state.pathParameters['bookId']!;
                    return NoTransitionPage(
                      key: state.pageKey,
                      child: EditBookScreen(bookId: bookId),
                    );
                  },
                ),
              ],
            ),

            // Transactions
            GoRoute(
              path: '/book/:bookId/transactions',
              pageBuilder: (context, state) {
                final bookId = state.pathParameters['bookId']!;
                return NoTransitionPage(
                  key: state.pageKey,
                  child: TransactionsListScreen(bookId: bookId),
                );
              },
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) {
                    final bookId = state.pathParameters['bookId']!;
                    final extra = state.extra as Map<String, dynamic>?;
                    return AddTransactionScreen(
                      bookId: bookId,
                      transactionType: extra?['type'] as String?,
                    );
                  },
                ),
                GoRoute(
                  path: ':transactionId',
                  builder: (context, state) {
                    final transactionId =
                        state.pathParameters['transactionId']!;
                    return TransactionDetailScreen(
                      transactionId: transactionId,
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) {
                        final transactionId =
                            state.pathParameters['transactionId']!;
                        return EditTransactionScreen(
                          transactionId: transactionId,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),

            // Categories
            GoRoute(
              path: '/book/:bookId/categories',
              pageBuilder: (context, state) {
                final bookId = state.pathParameters['bookId']!;
                return NoTransitionPage(
                  key: state.pageKey,
                  child: CategoriesListScreen(bookId: bookId),
                );
              },
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) {
                    final bookId = state.pathParameters['bookId']!;
                    final type = state.uri.queryParameters['type']!;
                    return AddCategoryScreen(bookId: bookId, initialType: type);
                  },
                ),
                GoRoute(
                  path: ':categoryId/edit',
                  builder: (context, state) {
                    final categoryId = state.pathParameters['categoryId']!;
                    return EditCategoryScreen(categoryId: categoryId);
                  },
                ),
              ],
            ),

            // Payment Modes
            GoRoute(
              path: '/book/:bookId/payment-modes',
              pageBuilder: (context, state) {
                final bookId = state.pathParameters['bookId']!;
                return NoTransitionPage(
                  key: state.pageKey,
                  child: PaymentModesListScreen(bookId: bookId),
                );
              },
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) {
                    final bookId = state.pathParameters['bookId']!;
                    return AddPaymentModeScreen(bookId: bookId);
                  },
                ),
                GoRoute(
                  path: ':paymentModeId/edit',
                  builder: (context, state) {
                    final paymentModeId =
                        state.pathParameters['paymentModeId']!;
                    return EditPaymentModeScreen(paymentModeId: paymentModeId);
                  },
                ),
              ],
            ),

            // Contacts
            GoRoute(
              path: '/book/:bookId/contacts',
              pageBuilder: (context, state) {
                final bookId = state.pathParameters['bookId']!;
                return NoTransitionPage(
                  key: state.pageKey,
                  child: ContactsListScreen(bookId: bookId),
                );
              },
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) {
                    final bookId = state.pathParameters['bookId']!;
                    return AddContactScreen(bookId: bookId);
                  },
                ),
                GoRoute(
                  path: ':contactId',
                  builder: (context, state) {
                    final contactId = state.pathParameters['contactId']!;
                    return ContactDetailScreen(contactId: contactId);
                  },
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) {
                        final contactId = state.pathParameters['contactId']!;
                        return EditContactScreen(contactId: contactId);
                      },
                    ),
                  ],
                ),
              ],
            ),

            // Reports
            GoRoute(
              path: '/book/:bookId/reports',
              pageBuilder: (context, state) {
                final bookId = state.pathParameters['bookId']!;
                final bookName = state.uri.queryParameters['bookName']!;
                return NoTransitionPage(
                  key: state.pageKey,
                  child: ExportScreen(bookId: bookId, bookName: bookName),
                );
              },
            ),

            // Search
            GoRoute(
              path: '/book/:bookId/search',
              builder: (context, state) {
                final bookId = state.pathParameters['bookId']!;
                return SearchScreen(bookId: bookId);
              },
            ),
          ],
        ),
      ],
    );
  }
}

// Helper extension for navigation
extension GoRouterExtension on BuildContext {
  void goToLogin() => go(AppRouter.login);
  void goToBooks() => go(AppRouter.books);
  void goToCreateBook() => go('/books/create');

  // Book navigation
  void goToBook(String bookId) => go('/book/$bookId');
  void goToBookTransactions(String bookId) => go('/book/$bookId/transactions');
  void goToBookCategories(String bookId) => go('/book/$bookId/categories');
  void goToBookPaymentModes(String bookId) => go('/book/$bookId/payment-modes');
  void goToBookContacts(String bookId) => go('/book/$bookId/contacts');
  void goToBookReports(String bookId, String bookName) =>
      go('/book/$bookId/reports?bookName=$bookName');

  // Transaction navigation
  void goToAddTransaction(String bookId, {String? type}) {
    go('/book/$bookId/transactions/add', extra: {'type': type});
  }

  void goToTransactionDetail(String bookId, String transactionId) =>
      go('/book/$bookId/transactions/$transactionId');

  // Contact navigation
  void goToAddContact(String bookId) => go('/book/$bookId/contacts/add');
  void goToContactDetail(String bookId, String contactId) =>
      go('/book/$bookId/contacts/$contactId');

  // Category navigation
  void goToCategoriesList(String bookId) => go('/book/$bookId/categories');
  void goToAddCategory(String bookId, String selectedType) =>
      go('/book/$bookId/categories/add?type=$selectedType');
  void goToEditCategory(String bookId, String categoryId) =>
      go('/book/$bookId/categories/$categoryId/edit');

  // Payment mode navigation
  void goToAddPaymentMode(String bookId) =>
      go('/book/$bookId/payment-modes/add');
}

/// This class was imported from the migration guide for GoRouter 5.0
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
