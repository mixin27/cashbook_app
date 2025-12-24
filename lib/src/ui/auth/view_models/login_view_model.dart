import 'package:logging/logging.dart';

import '../../../data/auth/repositories/auth_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class LoginViewModel {
  LoginViewModel({required AuthRepository authRepository})
    : _authRepository = authRepository {
    login = Command0(_signInWithGoogle);
  }

  final AuthRepository _authRepository;
  final _log = Logger('LoginViewModel');

  late Command0 login;

  // Future<Result<void>> _login((String, String) credentials) async {
  //   final (email, password) = credentials;
  //   final result = await _authRepository.login(
  //     email: email,
  //     password: password,
  //   );
  //   if (result is Error<void>) {
  //     _log.warning('Login failed! ${result.error}');
  //   }
  //   return result;
  // }

  Future<Result<void>> _signInWithGoogle() async {
    final result = await _authRepository.signInWithGoogle();
    if (result is Error<void>) {
      _log.warning('Login failed! ${result.error}');
    }
    return result;
  }
}
