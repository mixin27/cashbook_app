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
import '../ui/categories/screens/categories_list_screen.dart';
import '../ui/contacts/screens/contacts_list_screen.dart';
import '../ui/reports/screens/export_screen.dart';
import '../ui/settings/screens/settings_screen.dart';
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
      ),

      // Contacts
      GoRoute(
        path: '${Routes.bookDetail}/contacts',
        name: 'contacts',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          return ContactsListScreen(bookId: id);
        },
      ),

      // Transactions
      GoRoute(
        path: '${Routes.bookDetail}/transactions',
        name: 'transactions',
        builder: (context, state) {
          final id = state.pathParameters['bookId']!;
          return TransactionsListScreen(bookId: id);
        },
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
