import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../data/models/user.dart';

// Secure storage provider
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

// Auth state
enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? token;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.token,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? token,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      token: token ?? this.token,
      error: error,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
  String? get userId => user?.id;
}

// Auth notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final FlutterSecureStorage _storage;
  final Dio _dio;

  static const _tokenKey = 'auth_token';
  static const _baseUrl = 'http://10.0.2.2:3000/api/v1'; // Android emulator localhost

  AuthNotifier(this._storage)
      : _dio = Dio(BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        )),
        super(const AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      final token = await _storage.read(key: _tokenKey);
      
      if (token != null && token.isNotEmpty) {
        // Validate token by fetching user
        _dio.options.headers['Authorization'] = 'Bearer $token';
        final response = await _dio.get('/auth/me');
        
        if (response.statusCode == 200) {
          final userData = response.data['data']['user'];
          state = AuthState(
            status: AuthStatus.authenticated,
            user: User.fromJson(userData),
            token: token,
          );
          return;
        }
      }
      
      state = state.copyWith(status: AuthStatus.unauthenticated);
    } catch (e) {
      // Token invalid or expired
      await _storage.delete(key: _tokenKey);
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = response.data['data'];
        final token = data['token'];
        final userData = data['user'];

        await _storage.write(key: _tokenKey, value: token);
        _dio.options.headers['Authorization'] = 'Bearer $token';

        state = AuthState(
          status: AuthStatus.authenticated,
          user: User.fromJson(userData),
          token: token,
        );
        return true;
      }
      
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: 'Login failed',
      );
      return false;
    } on DioException catch (e) {
      String errorMessage = 'Login failed';
      if (e.response?.data != null) {
        errorMessage = e.response!.data['error']?['message'] ?? 'Login failed';
      }
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: errorMessage,
      );
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    
    try {
      final response = await _dio.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
      });

      if (response.statusCode == 201) {
        final data = response.data['data'];
        final token = data['token'];
        final userData = data['user'];

        await _storage.write(key: _tokenKey, value: token);
        _dio.options.headers['Authorization'] = 'Bearer $token';

        state = AuthState(
          status: AuthStatus.authenticated,
          user: User.fromJson(userData),
          token: token,
        );
        return true;
      }

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: 'Registration failed',
      );
      return false;
    } on DioException catch (e) {
      String errorMessage = 'Registration failed';
      if (e.response?.data != null) {
        errorMessage = e.response!.data['error']?['message'] ?? 'Registration failed';
      }
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: errorMessage,
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    _dio.options.headers.remove('Authorization');
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  String? get token => state.token;
}

// Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return AuthNotifier(storage);
});

// Convenience providers
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});
