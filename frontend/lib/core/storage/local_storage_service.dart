import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:super_app/core/utils/logger.dart';

class LocalStorageService {
  // 1. Private static instance
  static final LocalStorageService _instance = LocalStorageService._internal();
  String? get accessTokenSync => _cachedAccessToken;
  // 2. Factory constructor to return the same instance
  factory LocalStorageService() {
    return _instance;
  }

  // 3. Private named constructor
  LocalStorageService._internal() : _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  final FlutterSecureStorage _storage;

  // ⚡ MEMORY CACHE (RAM) VARIABLES
  String? _cachedAccessToken;
  String? _cachedRefreshToken;
  String? _cachedUserId;

  // 🔑 Keys
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _isDarkThemeKey = 'is_dark_theme';
  static const String _languageKey = 'language_code';

  // ===========================================================================
  // 🛡️ TOKEN MANAGEMENT (RAM + DISK)
  // ===========================================================================

  // --- Access Token ---
  Future<void> setAccessToken(String token) async {
    _cachedAccessToken = token;
    Logger.d(() => "💾 ACCESS TOKEN SAVED TO RAM: ${token.substring(0, 10)}...");
    try {
      await _storage.write(key: _accessTokenKey, value: token);
    } catch (e) {
      Logger.d(() => "⚠️ Disk write failed (ignoring): $e");
    }
  }

  Future<String?> getAccessToken() async {
    if (_cachedAccessToken != null) {
      Logger.d(() => "🚀 AccessToken found in RAM $_cachedAccessToken");
      return _cachedAccessToken;
    }

    try {
      Logger.d(() => "Reading AccessToken from Disk...");
      _cachedAccessToken = await _storage.read(key: _accessTokenKey);
      return _cachedAccessToken;
    } catch (e) {
      Logger.d(() => "⚠️ Disk read failed: $e");
      return null;
    }
  }

  // --- Refresh Token ---
  Future<void> setRefreshToken(String token) async {
    _cachedRefreshToken = token;
    try {
      await _storage.write(key: _refreshTokenKey, value: token);
    } catch (_) {}
  }

  Future<String?> getRefreshToken() async {
    if (_cachedRefreshToken != null) return _cachedRefreshToken;
    try {
      _cachedRefreshToken = await _storage.read(key: _refreshTokenKey);
    } catch (_) {}
    return _cachedRefreshToken;
  }

  // --- User ID ---
  Future<void> setUserId(String userId) async {
    _cachedUserId = userId;
    try {
      await _storage.write(key: _userIdKey, value: userId);
    } catch (_) {}
  }

  Future<String?> getUserId() async {
    if (_cachedUserId != null) return _cachedUserId;
    try {
      _cachedUserId = await _storage.read(key: _userIdKey);
    } catch (_) {}
    return _cachedUserId;
  }

  // ===========================================================================
  // ⚙️ OTHER SETTINGS
  // ===========================================================================

  Future<void> setIsDarkTheme(bool value) async {
    await _storage.write(key: _isDarkThemeKey, value: value.toString());
  }

  Future<bool> getIsDarkTheme() async {
    final value = await _storage.read(key: _isDarkThemeKey);
    return value == 'true';
  }

  Future<void> setLanguage(String langCode) async {
    await _storage.write(key: _languageKey, value: langCode);
  }

  Future<String?> getLanguage() async {
    return await _storage.read(key: _languageKey);
  }

  // --- CLEAR DATA (LOGOUT) ---
  Future<void> clearAll() async {
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    _cachedUserId = null;
    try {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _userIdKey);
    } catch (_) {}
  }
}