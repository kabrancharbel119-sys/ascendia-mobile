import 'api_service.dart';

class HealthService {
  final ApiService _apiService;
  
  HealthService(this._apiService);
  
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await _apiService.get('/health');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }
}
