import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;
  final String? otpPinId;
  final bool isPhoneVerified;

  AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.otpPinId,
    this.isPhoneVerified = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
    String? otpPinId,
    bool? isPhoneVerified,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      otpPinId: otpPinId ?? this.otpPinId,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(AuthState()) {
    tryAutoLogin();
  }

  Future<void> tryAutoLogin() async {
    final secureStorage = _ref.read(secureStorageProvider);
    final token = await secureStorage.read(key: 'auth_token');
    if (token != null) {
      await fetchMe();
    }
  }

  Future<void> fetchMe() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.get('/auth/me');
      if (response.data['success'] == true) {
        state = state.copyWith(
          user: UserModel.fromJson(response.data['user']),
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to fetch user profiles');
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/auth/register', data: {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
      });

      if (response.data['success'] == true) {
        final token = response.data['access_token'];
        final secureStorage = _ref.read(secureStorageProvider);
        await secureStorage.write(key: 'auth_token', value: token);

        state = state.copyWith(
          user: UserModel.fromJson(response.data['user']),
          isLoading: false,
        );
        return true;
      }
      return false;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.response?.data['message'] ?? 'Registration failed',
      );
      return false;
    }
  }

  Future<bool> login({required String login, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/auth/login', data: {
        'login': login,
        'password': password,
      });

      if (response.data['success'] == true) {
        final token = response.data['access_token'];
        final secureStorage = _ref.read(secureStorageProvider);
        await secureStorage.write(key: 'auth_token', value: token);

        state = state.copyWith(
          user: UserModel.fromJson(response.data['user']),
          isLoading: false,
        );
        return true;
      }
      return false;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.response?.data['message'] ?? 'Login failed',
      );
      return false;
    }
  }

  Future<bool> requestOtp({required String phone}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/auth/request-otp', data: {
        'phone': phone,
        'channel': 'whatsapp'
      });

      if (response.data['success'] == true) {
        state = state.copyWith(
          isLoading: false,
          otpPinId: response.data['pin_id'],
        );
        return true;
      }
      return false;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.response?.data['message'] ?? 'OTP Request failed',
      );
      return false;
    }
  }

  Future<bool> verifyOtp({required String phone, required String pin}) async {
    if (state.otpPinId == null) return false;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/auth/verify-otp', data: {
        'phone': phone,
        'pin_id': state.otpPinId,
        'pin': pin,
      });

      if (response.data['success'] == true) {
        final token = response.data['access_token'];
        if (token != null) {
          final secureStorage = _ref.read(secureStorageProvider);
          await secureStorage.write(key: 'auth_token', value: token);
          state = state.copyWith(
            user: UserModel.fromJson(response.data['user']),
            isLoading: false,
            isPhoneVerified: true,
          );
        } else {
          state = state.copyWith(isLoading: false, isPhoneVerified: true);
        }
        return true;
      }
      return false;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.response?.data['message'] ?? 'OTP verification failed',
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final dio = _ref.read(dioProvider);
      await dio.post('/auth/logout');
    } catch (_) {}
    final secureStorage = _ref.read(secureStorageProvider);
    await secureStorage.delete(key: 'auth_token');
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier(ref));
