import 'package:dio/dio.dart';
import '../../../core/api_config.dart';

class AuthService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.apiUrl,
    headers: ApiConfig.headers,
  ));

  // Inscription
  Future<Map<String, dynamic>> signup({
    required String phone,
    required String fullName,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/auth/signup', data: {
        'phone': phone,
        'full_name': fullName,
        'password': password,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur inscription: $e');
    }
  }

  // Connexion
  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });
      return response.data;
    } catch (e) {
      throw Exception('Erreur connexion: $e');
    }
  }
}