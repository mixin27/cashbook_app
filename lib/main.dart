import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/database/app_database.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/books_repository.dart';
import 'data/repositories/categories_repository.dart';
import 'data/repositories/contacts_repository.dart';
import 'data/repositories/payment_modes_repository.dart';
import 'data/repositories/search_repository.dart';
import 'data/repositories/transactions_repository.dart';
import 'data/services/firebase_auth_service.dart';
import 'data/services/local_auth_service.dart';
import 'firebase_options.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize services
  final database = AppDatabase();
  final firebaseAuthService = FirebaseAuthService();
  final localAuthService = LocalAuthService();

  // Initialize repositories
  final authRepository = AuthRepository(
    firebaseAuthService: firebaseAuthService,
    localAuthService: localAuthService,
    database: database,
  );
  final booksRepository = BooksRepository(database: database);

  final transactionsRepository = TransactionsRepository(database: database);
  final categoriesRepository = CategoriesRepository(database: database);
  final paymentModesRepository = PaymentModesRepository(database: database);
  final contactsRepository = ContactsRepository(database: database);
  final searchRepository = SearchRepository(database: database);

  runApp(
    MyApp(
      authRepository: authRepository,
      booksRepository: booksRepository,
      transactionsRepository: transactionsRepository,
      categoriesRepository: categoriesRepository,
      paymentModesRepository: paymentModesRepository,
      contactsRepository: contactsRepository,
      searchRepository: searchRepository,
      database: database,
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final BooksRepository booksRepository;
  final TransactionsRepository transactionsRepository;
  final CategoriesRepository categoriesRepository;
  final PaymentModesRepository paymentModesRepository;
  final ContactsRepository contactsRepository;
  final SearchRepository searchRepository;
  final AppDatabase database;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.booksRepository,
    required this.transactionsRepository,
    required this.categoriesRepository,
    required this.paymentModesRepository,
    required this.contactsRepository,
    required this.searchRepository,
    required this.database,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: authRepository),
        ),
        Provider<AppDatabase>.value(value: database),
        Provider<AuthRepository>.value(value: authRepository),
        Provider<BooksRepository>.value(value: booksRepository),
        Provider<TransactionsRepository>.value(value: transactionsRepository),
        Provider<CategoriesRepository>.value(value: categoriesRepository),
        Provider<PaymentModesRepository>.value(value: paymentModesRepository),
        Provider<ContactsRepository>.value(value: contactsRepository),
        Provider<SearchRepository>.value(value: searchRepository),
      ],
      child: Consumer2<ThemeProvider, AuthProvider>(
        builder: (context, themeProvider, authProvider, _) {
          return MaterialApp.router(
            title: 'CashBook',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: AppRouter.createRouter(
              authProvider: authProvider,
              isAuthenticated: authProvider.isAuthenticated,
              userId: authProvider.currentUser?.id,
            ),
          );
        },
      ),
    );
  }
}
