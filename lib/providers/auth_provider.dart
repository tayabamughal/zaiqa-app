import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Raw Firebase auth state (logged in / logged out)
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

/// Full app user profile (name, phone, role, etc.) from Firestore,
/// kept in sync with the Firebase auth state above.
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  // Wait for the first real auth state instead of returning null while loading.
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return null;
  return ref.watch(authServiceProvider).getCurrentUserData();
});

/// Handles login/signup/logout actions and exposes loading + error state
/// for the UI to react to.
class AuthController extends StateNotifier<AsyncValue<void>> {
  final AuthService _authService;

  AuthController(this._authService) : super(const AsyncValue.data(null));

  Future<bool> login({required String email, required String password}) async {
    state = const AsyncValue.loading();
    try {
      await _authService.login(email: email, password: password);
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(_authService.getErrorMessage(e), StackTrace.current);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signUp(
        name: name,
        email: email,
        password: password,
        phone: phone,
        address: address,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(_authService.getErrorMessage(e), StackTrace.current);
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = const AsyncValue.loading();
    try {
      await _authService.sendPasswordResetEmail(email);
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(_authService.getErrorMessage(e), StackTrace.current);
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
  }
}

final authControllerProvider =
StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref.watch(authServiceProvider));
});