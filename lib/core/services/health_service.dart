import 'package:dio/dio.dart';
import 'api_service.dart';

class HealthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await _apiService.get('/health');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Erreur de connexion: ${e.message}');
    }
  }
}