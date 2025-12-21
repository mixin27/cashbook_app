import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/auth/repositories/auth_repository.dart';
import '../ui/auth/screens/pin_setup_screen.dart';
import '../ui/auth/view_models/login_view_model.dart';
import '../ui/auth/screens/login_screen.dart';
import '../ui/books/screens/book_dashboard_screen.dart';
import '../ui/books/screens/books_list_screen.dart';
import '../ui/books/screens/create_book_screen.dart';
import '../ui/books/view_models/books_list_view_model.dart';
import '../ui/categories/screens/add_category_screen.dart';
import '../ui/categories/screens/categories_list_screen.dart';
import '../ui/categories/screens/edit_category_screen.dart';
import '../ui/contacts/screens/contact_detail_screen.dart';
import '../ui/contacts/screens/contacts_list_screen.dart';
import '../ui/contacts/screens/edit_contact_screen.dart';
import '../ui/payment_modes/screens/edit_payment_mode_screen.dart';
import '../ui/payment_modes/screens/payment_modes_list_screen.dart';
import '../ui/reports/screens/export_screen.dart';
import '../ui/search/screens/search_screen.dart';
import '../ui/settings/screens/settings_screen.dart';
import '../ui/transactions/screens/edit_transaction_screen.dart';
import '../ui/transactions/screens/transaction_detail_screen.dart';
import '../ui/transactions/screens/transactions_list_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

final _booksNavigatorKey = GlobalKey<NavigatorState>();
final _settingsNavigatorKey = GlobalKey<NavigatorState>();

GoRouter router(AuthRepository authRepository) {
  final user = authRepository.currentFirebaseUser;

  return GoRouter(
    initialLocation: Routes.home,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authRepository.authStateChanges),
    redirect: _redirect,
    routes: [
      GoRoute(path: Routes.home, redirect: (context, state) => Routes.books),

      // Auth
      GoRoute(
        path: Routes.login,
        name: 'login',
        builder: (context, state) {
          final viewModel = LoginViewModel(authRepository: context.read());
          return LoginScreen(viewModel: viewModel);
        },
      ),
      GoRoute(
        path: Routes.pinSetup,
        name: 'pin-setup',
        builder: (context, state) => const PinSetupScreen(),
      ),

      // App Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _booksNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.books,
                builder: (context, state) {
                  final viewModel = BooksListViewModel(
                    booksRepository: context.read(),
                    userRepository: context.read(),
                  );
                  return BooksListScreen(viewModel: viewModel);
                },
                routes: [
                  GoRoute(
                    path: 'create',
                    name: 'book-create',
                    builder: (context, state) {
                      return CreateBookScreen(userId: user?.uid ?? '');
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _settingsNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.settings,
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // Books
      GoRoute(
        path: Routes.bookDetail,
        name: 'book-detail',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          final name = state.uri.queryParameters['bookName'] ?? 'Untitled';
          return BookDashboardScreen(bookId: id, bookName: name);
        },
      ),

      // Categories
      GoRoute(
        path: '${Routes.bookDetail}/categories',
        name: 'categories',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          return CategoriesListScreen(bookId: id);
        },
        routes: [
          GoRoute(
            path: 'add',
            name: 'category-add',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final type = state.uri.queryParameters['type']!;
              return AddCategoryScreen(bookId: bookId, initialType: type);
            },
          ),
          GoRoute(
            path: ':categoryId/edit',
            name: 'category-edit',
            builder: (context, state) {
              final categoryId = state.pathParameters['categoryId']!;
              return EditCategoryScreen(categoryId: categoryId);
            },
          ),
          // GoRoute(
          //   path: ':categoryId',
          //   name: 'category-detail',
          //   builder: (context, state) {
          //     final id = state.pathParameters['bookId']!;
          //     final categoryId = state.pathParameters['categoryId']!;
          //     return CategoriesListScreen(bookId: id);
          //   },
          //   routes: [
          //     GoRoute(
          //       path: 'edit',
          //       name: 'category-edit',
          //       builder: (context, state) {
          //         final categoryId = state.pathParameters['categoryId']!;
          //         return EditCategoryScreen(categoryId: categoryId);
          //       },
          //     ),
          //   ],
          // ),
        ],
      ),

      // Contacts
      GoRoute(
        path: '${Routes.bookDetail}/contacts',
        name: 'contacts',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          return ContactsListScreen(bookId: id);
        },
        routes: [
          GoRoute(
            path: 'add',
            name: 'contact-add',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              return EditContactScreen(bookId: bookId);
            },
          ),
          GoRoute(
            path: ':contactId',
            name: 'contact-detail',
            builder: (context, state) {
              final contactId = state.pathParameters['contactId']!;
              return ContactDetailScreen(contactId: contactId);
            },
            routes: [
              GoRoute(
                path: 'edit',
                name: 'contact-edit',
                builder: (context, state) {
                  final bookId = state.pathParameters['bookId']!;
                  final contactId = state.pathParameters['contactId']!;
                  return EditContactScreen(
                    bookId: bookId,
                    contactId: contactId,
                  );
                },
              ),
            ],
          ),
        ],
      ),

      // Payment Modes
      GoRoute(
        path: '${Routes.bookDetail}/payment-modes',
        name: 'payment-modes',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          return PaymentModesListScreen(bookId: id);
        },
        routes: [
          GoRoute(
            path: 'add',
            name: 'payment-mode-add',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              return EditPaymentModeScreen(bookId: bookId);
            },
          ),
          GoRoute(
            path: ':paymentModeId/edit',
            name: 'payment-mode-edit',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final paymentModeId = state.pathParameters['paymentModeId']!;
              return EditPaymentModeScreen(
                bookId: bookId,
                paymentModeId: paymentModeId,
              );
            },
          ),
        ],
      ),

      // Transactions
      GoRoute(
        path: '${Routes.bookDetail}/transactions',
        name: 'transactions',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          return TransactionsListScreen(bookId: id);
        },
        routes: [
          GoRoute(
            path: 'add',
            name: 'transaction-add',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final type = state.uri.queryParameters['type'];
              return EditTransactionScreen(bookId: bookId, initialType: type);
            },
          ),
          GoRoute(
            path: ':transactionId',
            name: 'transaction-detail',
            builder: (context, state) {
              final transactionId = state.pathParameters['transactionId']!;
              return TransactionDetailScreen(transactionId: transactionId);
            },
            routes: [
              GoRoute(
                path: 'edit',
                name: 'transaction-edit',
                builder: (context, state) {
                  final bookId = state.pathParameters['bookId']!;
                  final transactionId = state.pathParameters['transactionId']!;
                  return EditTransactionScreen(
                    bookId: bookId,
                    transactionId: transactionId,
                  );
                },
              ),
            ],
          ),
        ],
      ),

      // Reports
      GoRoute(
        path: '${Routes.bookDetail}/reports',
        name: 'reports',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          final name = state.uri.queryParameters['bookName'] ?? 'Untitled';
          return ExportScreen(bookId: id, bookName: name);
        },
      ),

      // Search
      GoRoute(
        path: '${Routes.bookDetail}/search',
        name: 'search',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          return SearchScreen(bookId: id);
        },
      ),
    ],
  );
}

Future<String?> _redirect(BuildContext context, GoRouterState state) async {
  // if the user is not logged in, they need to login
  final loggedIn = context.read<AuthRepository>().isSignedIn;
  final loggingIn = state.matchedLocation == Routes.login;
  if (!loggedIn) {
    return Routes.login;
  }

  // if the user is logged in but still on the login page, send them to
  // the home page
  if (loggingIn) {
    return Routes.home;
  }

  // no need to redirect at all
  return null;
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
