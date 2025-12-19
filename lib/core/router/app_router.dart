import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/pin_setup_screen.dart';
import '../../presentation/screens/books/book_detail_screen.dart';
import '../../presentation/screens/books/books_list_screen.dart';
import '../../presentation/screens/books/create_book_screen.dart';
import '../../presentation/screens/books/edit_book_screen.dart';
import '../../presentation/screens/home/home_shell.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/transactions/add_transaction_screen.dart';
import '../../presentation/screens/transactions/edit_transaction_screen.dart';
import '../../presentation/screens/transactions/transaction_detail_screen.dart';
import '../../presentation/screens/transactions/transactions_list_screen.dart';

class AppRouter {
  static const String login = '/login';
  static const String pinSetup = '/pin-setup';
  static const String home = '/';
  static const String books = '/books';
  static const String createBook = '/books/create';
  static const String bookDetail = '/books/:bookId';
  static const String editBook = '/books/:bookId/edit';
  static const String transactions = '/transactions';
  static const String addTransaction = '/transactions/add';
  static const String settings = '/settings';

  static GoRouter createRouter({
    required AuthProvider authProvider,
    required bool isAuthenticated,
    required String? userId,
  }) {
    return GoRouter(
      debugLogDiagnostics: true,
      initialLocation: isAuthenticated ? home : login,
      redirect: (context, state) {
        final isLoginRoute = state.matchedLocation == login;

        // Redirect to login if not authenticated
        if (!isAuthenticated && !isLoginRoute) {
          return login;
        }

        // Redirect to home if authenticated and on login page
        if (isAuthenticated && isLoginRoute) {
          return home;
        }

        return null;
      },
      routes: [
        // Auth routes (outside shell)
        GoRoute(path: login, builder: (context, state) => const LoginScreen()),
        GoRoute(
          path: pinSetup,
          builder: (context, state) => const PinSetupScreen(),
        ),

        // Main app with bottom navigation shell
        ShellRoute(
          builder: (context, state, child) {
            return HomeShell(
              userId: userId ?? '',
              authProvider: authProvider,
              child: child,
            );
          },
          routes: [
            // Books tab
            GoRoute(
              path: home,
              pageBuilder: (context, state) => NoTransitionPage(
                key: state.pageKey,
                child: BooksListScreen(userId: userId ?? ''),
              ),
              routes: [
                // Create book (full screen)
                GoRoute(
                  path: 'create',
                  builder: (context, state) =>
                      CreateBookScreen(userId: userId ?? ''),
                ),
                // Book detail
                GoRoute(
                  path: 'book/:bookId',
                  builder: (context, state) {
                    final bookId = state.pathParameters['bookId']!;
                    return BookDetailScreen(bookId: bookId);
                  },
                  routes: [
                    // Edit book
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) {
                        final bookId = state.pathParameters['bookId']!;
                        return EditBookScreen(bookId: bookId);
                      },
                    ),
                    // Transactions for book
                    GoRoute(
                      path: 'transactions',
                      builder: (context, state) {
                        final bookId = state.pathParameters['bookId']!;
                        return TransactionsListScreen(bookId: bookId);
                      },
                      routes: [
                        // Add transaction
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
                        // Transaction detail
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
                            // Edit transaction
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
                  ],
                ),
              ],
            ),

            // Settings tab
            GoRoute(
              path: '/settings',
              pageBuilder: (context, state) => NoTransitionPage(
                key: state.pageKey,
                child: SettingsScreen(authProvider: authProvider),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Helper extension for navigation
extension GoRouterExtension on BuildContext {
  // Navigation helpers
  void goToLogin() => go(AppRouter.login);
  void goToHome() => go(AppRouter.home);
  void goToSettings() => go(AppRouter.settings);

  // Books
  void goToCreateBook() => go('/create');
  void goToBookDetail(String bookId) => go('/book/$bookId');
  void goToEditBook(String bookId) => go('/book/$bookId/edit');

  // Transactions
  void goToTransactions(String bookId) => go('/book/$bookId/transactions');
  void goToAddTransaction(String bookId, {String? type}) {
    go('/book/$bookId/transactions/add', extra: {'type': type});
  }

  void goToTransactionDetail(String bookId, String transactionId) =>
      go('/book/$bookId/transactions/$transactionId');
  void goToEditTransaction(String bookId, String transactionId) =>
      go('/book/$bookId/transactions/$transactionId/edit');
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
