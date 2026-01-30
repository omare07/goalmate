// API Client Provider
// Provides a singleton instance of ApiClient for dependency injection

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_client.dart';

// Provider for ApiClient
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
