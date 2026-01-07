import 'package:dio/dio.dart';
import 'interceptors.dart';
import '../local/hive_service.dart';

class DioClient {
  final Dio _dio;

  DioClient(HiveService hiveService)
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://dummyjson.com',
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    _dio.interceptors.add(LoggerInterceptor());
    _dio.interceptors.add(AuthInterceptor(hiveService));
  }

  Dio get dio => _dio;
}
