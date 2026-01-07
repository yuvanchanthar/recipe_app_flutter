import '../../../core/errors/failure.dart';
import 'user_entity.dart';

abstract class AuthRepository {
  Future<User> login(String username, String password);
  Future<void> logout();
  Future<User?> getCurrentUser();
}
