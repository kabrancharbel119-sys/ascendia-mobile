import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import 'api_service.dart';

class GoalsService {
  final ApiService _apiService = ApiService();
  final _uuid = const Uuid();

  Future<Map<String, dynamic>> createGoal({
    required String productModelId,
    required String merchantId,
    required int targetAmountXof,
    required int commitmentThresholdPct,
  }) async {
    try {
      final response = await _apiService.post('/goals', data: {
        'product_model_id': productModelId,
        'merchant_id': merchantId,
        'target_amount_xof': targetAmountXof,
        'commitment_threshold_pct': commitmentThresholdPct,
      });
      return response.data;
    } on DioException catch (e) {
      print('Erreur création goal: ${e.message}');
      throw Exception('Erreur lors de la création de l\'objectif');
    }
  }

  Future<Map<String, dynamic>?> getActiveGoal(String userId) async {
    try {
      final response = await _apiService.get('/goals/active/$userId');
      
      // Si le backend retourne null, une string vide, ou "null"
      if (response.data == null || 
          response.data == '' || 
          response.data == 'null' ||
          response.data is String) {
        return null;
      }
      
      return response.data as Map<String, dynamic>?;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw Exception('Erreur lors de la récupération de l\'objectif');
    }
  }

  Future<Map<String, dynamic>> deposit({
    required String goalId,
    required int amountXof,
  }) async {
    try {
      // Générer une idempotency key unique
      final idempotencyKey = 'deposit_${goalId}_${amountXof}_${_uuid.v4()}';
      
      final response = await _apiService.post('/payments/deposit', data: {
        'goal_id': goalId,
        'amount_xof': amountXof,
        'idempotency_key': idempotencyKey,
      });
      return response.data;
    } on DioException catch (e) {
      print('Erreur dépôt: ${e.message}');
      throw Exception('Erreur lors du dépôt');
    }
  }

  Future<Map<String, dynamic>> withdraw({
    required String goalId,
    required int amountXof,
  }) async {
    try {
      // Générer une idempotency key unique
      final idempotencyKey = 'withdraw_${goalId}_${amountXof}_${_uuid.v4()}';
      
      final response = await _apiService.post('/payments/withdraw', data: {
        'goal_id': goalId,
        'amount_xof': amountXof,
        'idempotency_key': idempotencyKey,
      });
      return response.data;
    } on DioException catch (e) {
      print('Erreur retrait: ${e.message}');
      throw Exception('Erreur lors du retrait');
    }
  }

  // Débloquer un objectif à 100%
  Future<Map<String, dynamic>> unlock(String goalId) async {
    try {
      final response = await _apiService.post('/goals/$goalId/unlock');
      return response.data;
    } on DioException catch (e) {
      if (e.response?.data != null && e.response!.data['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Erreur lors du déblocage');
    }
  }
}