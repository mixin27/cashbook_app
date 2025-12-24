import 'package:cashbook_app/src/utils/result.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'user_repository.dart';

class UserRepositoryFirebase implements UserRepository {
  @override
  Future<Result<User>> getUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return Result.error(Exception('User not found'));
      }
      return Result.ok(user);
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }
}
