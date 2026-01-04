import 'package:dio/dio.dart';
import 'api_service.dart';

class WalletService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getWallet(String userId) async {
    try {
      final response = await _apiService.get('/wallet/$userId');
      final data = response.data;
      
      // Convertir les strings en nombres
      return {
        'available_balance': _parseBalance(data['available_balance']),
        'locked_balance': _parseBalance(data['locked_balance']),
        'total_balance': _parseBalance(data['total_balance']),
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // Wallet pas trouvé, retourner 0
        return {
          'available_balance': 0,
          'locked_balance': 0,
          'total_balance': 0,
        };
      }
      throw Exception('Erreur lors de la récupération du wallet: ${e.message}');
    }
  }

  // Helper pour parser les balances (string ou number -> int)
  int _parseBalance(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed?.toInt() ?? 0;
    }
    return 0;
  }
}