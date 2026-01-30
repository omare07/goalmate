// Authentication Service
// Handles all authentication related API calls

import '../data/models/user.dart';
import '../data/models/auth_response.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
  }) async {
    return await _apiClient.post(
      '/auth/register',
      data: {
        'email': email,
        'password': password,
        'name': name,
      },
      fromJson: (json) => AuthResponse.fromJson(json),
    );
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
      fromJson: (json) => AuthResponse.fromJson(json),
    );

    // Save token
    await _apiClient.saveToken(response.token);

    return response;
  }

  Future<void> logout() async {
    await _apiClient.post(
      '/auth/logout',
      data: {},
      fromJson: (json) => json,
    );
    await _apiClient.clearToken();
  }

  Future<User> getCurrentUser() async {
    return await _apiClient.get(
      '/auth/me',
      fromJson: (json) => User.fromJson(json['user']),
    );
  }

  Future<String> refreshToken() async {
    final response = await _apiClient.post(
      '/auth/refresh',
      data: {},
      fromJson: (json) => TokenResponse.fromJson(json),
    );

    await _apiClient.saveToken(response.token);
    return response.token;
  }

  Future<bool> isAuthenticated() async {
    final token = await _apiClient.getToken();
    return token != null && token.isNotEmpty;
  }
}
