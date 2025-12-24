import 'package:firebase_auth/firebase_auth.dart';

import '../../utils/result.dart';

/// Data source for user related data
abstract class UserRepository {
  /// Get current user
  Future<Result<User>> getUser();
}
