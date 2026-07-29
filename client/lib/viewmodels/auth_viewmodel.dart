import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../core/auth_state.dart';
import '../repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authViewModelProvider = StateNotifierProvider<AuthViewModel, AuthState>((
  ref,
) {
  return AuthViewModel(ref.read(authRepositoryProvider));
});

class AuthViewModel extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthViewModel(this._repository) : super(AuthInitial());

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      state = AuthLoading();

      final user = await _repository.register(
        username: username,
        email: email,
        password: password,
      );

      state = AuthAuthenticated(user);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      state = AuthLoading();

      final user = await _repository.login(email: email, password: password);

      state = AuthAuthenticated(user);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> checkAuth() async {
    if (state is! AuthAuthenticated) {
      state = AuthLoading();
    }

    try {
      final user = await _repository.getCurrentUser();

      if (user == null) {
        state = Unauthenticated();
        return;
      }

      state = AuthAuthenticated(user);
    } catch (_) {
      state = Unauthenticated();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = Unauthenticated();
  }

  void clearError() {
    if (state is AuthError) {
      state = Unauthenticated();
    }
  }
}
