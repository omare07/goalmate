/// Global application configuration
class AppConfig {
  /// Set to true during development to enable mock data fallbacks
  /// When true, screens will show mock data if backend is unavailable
  static const bool isDevelopmentMode = true;
  
  /// Enable mock data even when backend is available (for testing UI)
  /// Set to true to completely bypass backend and use only mock data
  static const bool forceMockData = true;
  
  /// API base URL
  static const String apiBaseUrl = 'http://localhost:3000';
  
  /// Enable verbose logging
  static const bool enableLogging = isDevelopmentMode;
  
  /// Timeout for API requests (in seconds)
  static const int apiTimeout = 10;
  
  /// Show debug banners
  static const bool showDebugBanner = isDevelopmentMode;
}
