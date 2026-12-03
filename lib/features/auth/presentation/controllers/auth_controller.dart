import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import '../../domain/models/user_model.dart';
import '../../../profile/data/repositories/profile_repository.dart';

String _signupErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['detail'] is String) {
      final detail = (data['detail'] as String).trim();
      if (detail.isNotEmpty) return detail;
    }
  }
  return 'Unable to create your account. Check the details and try again.';
}

class AuthState {
  final UserModel? user;
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;
  final String? infoMessage;
  final bool? onboardingComplete;

  const AuthState({
    this.user,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.errorMessage,
    this.infoMessage,
    this.onboardingComplete,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
    String? infoMessage,
    bool? onboardingComplete,
  }) {
    return AuthState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      infoMessage: infoMessage,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  AuthNotifier(this._authRepository, this._profileRepository)
    : super(const AuthState());

  Future<void> restoreSession() async {
    try {
      final user = await _authRepository.restoreSession();
      if (user == null) {
        state = const AuthState();
        return;
      }
      try {
        final profile = await _profileRepository.getProfile();
        state = AuthState(
          user: user,
          isAuthenticated: true,
          onboardingComplete: profile.onboardingComplete,
        );
      } catch (_) {
        state = AuthState(
          user: user,
          isAuthenticated: true,
          errorMessage:
              'Your profile could not be loaded. Check your connection.',
        );
      }
    } catch (_) {
      state = const AuthState(
        errorMessage: 'Your saved session could not be restored.',
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      infoMessage: null,
    );
    try {
      final user = await _authRepository.login(email, password);
      bool? onboardingComplete;
      String? profileError;
      try {
        onboardingComplete =
            (await _profileRepository.getProfile()).onboardingComplete;
      } catch (_) {
        profileError = 'Signed in, but your profile could not be loaded.';
      }
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        onboardingComplete: onboardingComplete,
        errorMessage: profileError,
      );
      return true;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to sign in. Check your email and password.',
      );
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      infoMessage: null,
    );
    try {
      final user = await _authRepository.register(name, email, password);
      bool? onboardingComplete;
      String? profileError;
      try {
        onboardingComplete =
            (await _profileRepository.getProfile()).onboardingComplete;
      } catch (_) {
        profileError = 'Account created, but your profile could not be loaded.';
      }
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        onboardingComplete: onboardingComplete,
        errorMessage: profileError,
      );
      return true;
    } on EmailConfirmationPendingException {
      state = state.copyWith(
        isLoading: false,
        infoMessage: 'Account created. Confirm your email, then log in.',
      );
      return false;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _signupErrorMessage(error),
      );
      return false;
    }
  }

  void markOnboardingComplete() {
    state = state.copyWith(onboardingComplete: true, errorMessage: null);
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _authRepository.logout();
    } finally {
      state = const AuthState();
    }
  }
}

final authControllerProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository, ref.watch(profileRepositoryProvider));
});
