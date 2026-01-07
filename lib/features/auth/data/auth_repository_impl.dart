import 'package:dio/dio.dart';
import '../../../core/errors/failure.dart';
import '../../../core/local/hive_service.dart';
import '../../../core/network/dio_client.dart';
import '../domain/auth_repository.dart';
import '../domain/user_entity.dart';
import 'user_model.dart';
import 'dart:convert';

class AuthRepositoryImpl implements AuthRepository {
  final DioClient _dioClient;
  final HiveService _hiveService;

  AuthRepositoryImpl(this._dioClient, this._hiveService);

  @override
  Future<User> login(String username, String password) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );

      final userModel = UserModel.fromJson(response.data);
      
      // Save token and user details to local storage
      await _hiveService.put(HiveService.authBox, 'token', userModel.token);
      await _hiveService.put(HiveService.authBox, 'user', jsonEncode(userModel.toJson()));

      return userModel;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.receiveTimeout || 
          e.type == DioExceptionType.sendTimeout) {
         throw NetworkFailure('Connection timed out. Please try again.');
      } else if (e.type == DioExceptionType.connectionError) {
         throw NetworkFailure('No internet connection.');
      } else if (e.response != null) {
        if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
          throw AuthFailure('Invalid username or password.'); // Specific message
        }
        throw AuthFailure(e.response?.data['message'] ?? 'Login failed. Please try again.');
      } else {
        throw NetworkFailure('Network error. Check your connection.');
      }
    } catch (e) {
      throw Failure(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    await _hiveService.delete(HiveService.authBox, 'token');
    await _hiveService.delete(HiveService.authBox, 'user');
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final userString = _hiveService.get(HiveService.authBox, 'user');
      if (userString != null) {
        return UserModel.fromJson(jsonDecode(userString));
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
