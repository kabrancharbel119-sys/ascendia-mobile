import 'package:dio/dio.dart';
import 'api_service.dart';

class ProductsService {
  final ApiService _apiService = ApiService();

  Future<List<Map<String, dynamic>>> getAllProducts() async {
    try {
      final response = await _apiService.get('/products');
      
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(
          response.data.map((item) => Map<String, dynamic>.from(item))
        );
      }
      
      return [];
    } on DioException catch (e) {
      print('Erreur products: ${e.message}');
      throw Exception('Erreur lors de la récupération des produits');
    }
  }
}