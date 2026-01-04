import 'package:dio/dio.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> signup({
    required String phone,
    required String fullName,
    required String password,
  }) async {
    try {
      final response = await _apiService.post('/auth/signup', data: {
        'phone': phone,
        'full_name': fullName,
        'password': password,
      });

      return response.data;
    } on DioException catch (e) {
      if (e.response?.data != null && e.response!.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Erreur lors de l\'inscription');
    }
  }

  Future<Map<String, dynamic>> login(String phone, String password) async {
    try {
      final response = await _apiService.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });

      return response.data;
    } on DioException catch (e) {
      if (e.response?.data != null && e.response!.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Erreur lors de la connexion');
    }
  }
}