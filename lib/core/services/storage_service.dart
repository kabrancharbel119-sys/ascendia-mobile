import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // Clés
  static const String _keyToken = 'auth_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserName = 'user_name';
  static const String _keyBetaInfoSeen = 'beta_info_seen';

  // Sauvegarder les données de connexion
  Future<void> saveLoginData({
    required String token,
    required String userId,
    required String phone,
    required String fullName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserPhone, phone);
    await prefs.setString(_keyUserName, fullName);
  }

  // Récupérer le token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  // Récupérer le userId
  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  // Récupérer le téléphone
  Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserPhone);
  }

  // Récupérer le nom
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  // Vérifier si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Marquer que l'utilisateur a vu l'info bêta
  Future<void> setBetaInfoSeen(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBetaInfoSeen, value);
  }

  // Vérifier si l'utilisateur a déjà vu l'info bêta
  Future<bool> hasBetaInfoBeenSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBetaInfoSeen) ?? false;
  }

  // Se déconnecter (supprimer seulement les données d'auth, garder beta_info_seen)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserPhone);
    await prefs.remove(_keyUserName);
    // On garde _keyBetaInfoSeen pour ne pas revoir la page Beta Info !
  }

  // Supprimer une clé spécifique
  Future<void> delete(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
