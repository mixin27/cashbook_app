import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/auth/repositories/auth_repository.dart';
import '../data/auth/services/firebase_auth_service.dart';
import '../data/auth/services/local_auth_service.dart';
import '../data/books/repositories/book_repository.dart';
import '../data/categories/repositories/category_repository.dart';
import '../data/contacts/repositories/contacts_repository.dart';
import '../data/database/app_database.dart';
import '../data/payment_methods/repositories/payment_modes_repository.dart';
import '../data/search/repositories/search_repository.dart';
import '../data/transactions/repositories/transactions_repository.dart';
import '../data/user/user_repository.dart';
import '../data/user/user_repository_firebase.dart';
import '../ui/core/theme/theme_provider.dart';

/// Shared providers for all configurations.
List<SingleChildWidget> _sharedProviders = [
  ChangeNotifierProvider(create: (_) => ThemeProvider()),
];

/// Configure dependencies for local data.
/// This dependency list uses repositories that provide local data.
/// The user is always logged in.
List<SingleChildWidget> get providersLocal {
  return [
    Provider.value(value: AppDatabase()),
    Provider.value(value: FirebaseAuthService()),
    Provider.value(value: LocalAuthService()),
    Provider(
      create: (context) => AuthRepository(
        firebaseAuthService: context.read(),
        localAuthService: context.read(),
        database: context.read(),
      ),
    ),
    Provider(create: (context) => UserRepositoryFirebase() as UserRepository),
    Provider(create: (context) => BooksRepository(database: context.read())),
    Provider(
      create: (context) => TransactionsRepository(database: context.read()),
    ),
    Provider(
      create: (context) => CategoriesRepository(database: context.read()),
    ),
    Provider(
      create: (context) => PaymentModesRepository(database: context.read()),
    ),
    Provider(create: (context) => ContactsRepository(database: context.read())),
    Provider(create: (context) => SearchRepository(database: context.read())),
    ..._sharedProviders,
  ];
}
