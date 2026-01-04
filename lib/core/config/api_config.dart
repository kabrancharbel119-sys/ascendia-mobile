/// CONFIGURATION API
/// Configuration centralisée pour l'accès à l'API backend

class ApiConfig {
  // ============================================
  // ENVIRONMENT
  // ============================================
  
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  // ============================================
  // BASE URL
  // ============================================
  
  static String get baseUrl {
    switch (environment) {
      case 'production':
        return 'https://api.ascendia.ci/v1';
      
      case 'staging':
        return 'https://api-staging.ascendia.ci/v1';
      
      case 'development':
default:
  return 'https://ascendia-backend.onrender.com/api/v1';
    }
  }

  // ============================================
  // TIMEOUTS
  // ============================================
  
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ============================================
  // HEADERS
  // ============================================
  
  static Map<String, String> get defaultHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Client-Platform': 'mobile',
        'X-Client-Version': '1.0.0',
      };

  // ============================================
  // ENDPOINTS
  // ============================================
  
  // Auth
  static const String signupEndpoint = '/auth/signup';
  static const String verifyOtpEndpoint = '/auth/verify-otp';
  static const String loginEndpoint = '/auth/login';
  static const String refreshTokenEndpoint = '/auth/refresh';

  // Wallet
  static const String walletEndpoint = '/wallet';
  static const String walletLedgerEndpoint = '/wallet/ledger';

  // Goals
  static const String goalsEndpoint = '/goals';
  static String goalDetailEndpoint(String id) => '/goals/$id';
  static String goalDepositEndpoint(String id) => '/goals/$id/deposit';
  static String goalWithdrawEndpoint(String id) => '/goals/$id/withdraw';
  static String goalEngageEndpoint(String id) => '/goals/$id/engage';
  static String goalUnlockEndpoint(String id) => '/goals/$id/unlock';

  // Products
  static const String categoriesEndpoint = '/catalog/categories';
  static const String productsEndpoint = '/catalog/products';
  static String productDetailEndpoint(String id) => '/catalog/products/$id';
  static String productModelsEndpoint(String id) => '/catalog/products/$id/models';

  // Profile
  static const String profileEndpoint = '/profile';
  static const String tierStatusEndpoint = '/profile/tier-status';

  // Payments
  static const String initiateDepositEndpoint = '/payments/deposit/initiate';
  static const String initiateWithdrawEndpoint = '/payments/withdraw/initiate';

  // ============================================
  // STORAGE KEYS
  // ============================================
  
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String onboardingCompletedKey = 'onboarding_completed';
}
