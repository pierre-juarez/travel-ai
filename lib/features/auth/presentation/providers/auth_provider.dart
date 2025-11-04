import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_ai/features/auth/infrastructure/datasources/auth_datasource_firebase.dart';
import 'package:travel_ai/features/auth/infrastructure/repositories/auth_repository_impl.dart';
import 'package:travel_ai/utils/logger.dart';

// ---------------------- DATASOURCE ----------------------
final Provider<AuthDatasourceFirebase> authDatasourceProvider = Provider<AuthDatasourceFirebase>(
  (Ref ref) => AuthDatasourceFirebase(),
);

// ---------------------- REPOSITORY ----------------------
final Provider<AuthRepositoryImpl> authRepositoryProvider = Provider<AuthRepositoryImpl>(
  (Ref ref) => AuthRepositoryImpl(ref.watch(authDatasourceProvider)),
);

// ---------------------- CURRENT USER STREAM ----------------------
final StreamProvider<String?> currentUserProvider = StreamProvider<String?>(
  (Ref ref) => ref.watch(authDatasourceProvider).authStateChanges(),
);

// ---------------------- AUTH STATE ----------------------
enum AuthStatus { authenticated, unauthenticated, loading }

class AuthState {
  const AuthState({required this.status, this.userId, this.error});

  factory AuthState.initial() => const AuthState(status: AuthStatus.loading);
  final AuthStatus status;
  final String? userId;
  final String? error;

  AuthState copyWith({AuthStatus? status, String? userId, String? error}) =>
      AuthState(status: status ?? this.status, userId: userId ?? this.userId, error: error ?? this.error);
}

// ---------------------- AUTH NOTIFIER ----------------------
class AuthNotifier extends Notifier<AuthState> {
  late final AuthRepositoryImpl _repository;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    unawaited(_checkAuthStatus());
    return AuthState.initial();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final String? userId = await _repository.getCurrentUserId();
      infoLog('AuthNotifier._checkAuthStatus: userId=$userId');
      if (userId != null) {
        state = AuthState(status: AuthStatus.authenticated, userId: userId);
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, error: e.toString());
    }
  }

  Future<void> signIn(String email, String password) async {
    state = const AuthState(status: AuthStatus.loading);
    try {
      final String? userId = await _repository.signIn(email, password);
      infoLog('AuthNotifier.signIn: userId=$userId');
      state = AuthState(
        status: userId != null ? AuthStatus.authenticated : AuthStatus.unauthenticated,
        userId: userId,
        error: userId == null ? 'Error al iniciar sesión' : null,
      );
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, error: e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    state = const AuthState(status: AuthStatus.loading);
    try {
      final String? userId = await _repository.signUp(email, password, name);
      infoLog('AuthNotifier.signUp: userId=$userId');
      state = AuthState(
        status: userId != null ? AuthStatus.authenticated : AuthStatus.unauthenticated,
        userId: userId,
        error: userId == null ? 'Error al crear cuenta' : null,
      );
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, error: e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    infoLog('AuthNotifier.signOut');
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> resetPassword(String email) async {
    try {
      await _repository.resetPassword(email);
      infoLog('AuthNotifier.resetPassword: Email sent to $email');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
}

// ---------------------- PROVIDER PRINCIPAL ----------------------
final NotifierProvider<AuthNotifier, AuthState> authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
