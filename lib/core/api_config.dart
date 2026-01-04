class ApiConfig {
  // URL du backend
  static const String baseUrl = 'https://ascendia-backend.onrender.com/api/v1';
  
  // Pour dev local (si backend local actif)
  static const String devUrl = 'http://localhost:3000/api/v1';
  
  // Utilise baseUrl en production
  static const String apiUrl = baseUrl;
  
  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Headers avec token
  static Map<String, String> headersWithToken(String token) => {
    ...headers,
    'Authorization': 'Bearer $token',
  };
}