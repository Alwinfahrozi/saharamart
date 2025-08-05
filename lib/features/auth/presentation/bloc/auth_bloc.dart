// ================================
// lib/features/auth/presentation/bloc/auth_bloc.dart
// ================================
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/entities/user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  final StorageService _storageService = StorageService();

  AuthBloc(this._authService) : super(AuthInitial()) {
    on<AuthInitializeRequested>(_onInitializeRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthGoogleSignInRequested>(_onGoogleSignInRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);
  }

  void _onInitializeRequested(
      AuthInitializeRequested event,
      Emitter<AuthState> emit,
      ) async {
    try {
      if (_authService.isLoggedIn) {
        // Get user data from storage
        final userData = _storageService.getUserData();

        if (userData != null) {
          final user = User.fromJson(userData);
          emit(AuthAuthenticated(user: user));
        } else {
          // User is logged in Firebase but no local data, get from Firebase
          final currentUser = _authService.currentUser;
          if (currentUser != null) {
            final user = User(
              id: currentUser.uid,
              name: currentUser.displayName ?? 'User',
              email: currentUser.email ?? '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );

            // Save to local storage
            await _storageService.saveUserData(user.toJson());
            emit(AuthAuthenticated(user: user));
          } else {
            emit(AuthUnauthenticated());
          }
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  void _onLoginRequested(
      AuthLoginRequested event,
      Emitter<AuthState> emit,
      ) async {
    print('🔵 Starting login for: ${event.email}');
    emit(AuthLoading());

    try {
      print('🟡 Calling AuthService.loginWithEmailPassword...');
      final response = await _authService.loginWithEmailPassword(
        event.email,
        event.password,
      );

      print('🟢 Auth service response received');
      print('🟡 Response keys: ${response.keys.toList()}');
      print('🟡 Response success: ${response['success']}');
      print('🟡 Response message: ${response['message']}');

      if (response['user'] != null) {
        print('🟡 User data found, processing...');
        print('🟡 User data type: ${response['user'].runtimeType}');
        print('🟡 User data content: ${response['user']}');

        try {
          print('🟡 Creating User object from JSON...');
          final user = User.fromJson(response['user']);
          print('🟢 User object created successfully: ${user.name} (${user.email})');
          emit(AuthAuthenticated(user: user));
          print('🟢 AuthAuthenticated state emitted');
        } catch (userError) {
          print('🔴 Error creating User object: $userError');
          print('🔴 User error type: ${userError.runtimeType}');

          // Fallback: create user manually
          print('🟡 Creating fallback user...');
          final userData = response['user'] as Map<String, dynamic>;
          final fallbackUser = User(
            id: userData['id']?.toString() ?? 'unknown',
            name: userData['name']?.toString() ?? 'Unknown User',
            email: userData['email']?.toString() ?? event.email,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          print('🟢 Fallback user created: ${fallbackUser.name}');
          emit(AuthAuthenticated(user: fallbackUser));
        }
      } else {
        print('🔴 No user data in response');
        emit(AuthError(message: 'Data user tidak ditemukan'));
      }
    } catch (e, stackTrace) {
      print('🔴 Login error: $e');
      print('🔴 Error type: ${e.runtimeType}');
      print('🔴 Stack trace: $stackTrace');
      emit(AuthError(message: e.toString()));
    }
  }

  void _onRegisterRequested(
      AuthRegisterRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());
    try {
      final response = await _authService.registerWithEmailPassword(
        email: event.email,
        password: event.password,
        name: event.name,
        phone: event.phone,
      );

      if (response['user'] != null) {
        final user = User.fromJson(response['user']);
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthError(message: 'Data user tidak ditemukan'));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  void _onGoogleSignInRequested(
      AuthGoogleSignInRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());
    try {
      final response = await _authService.signInWithGoogle();

      if (response['user'] != null) {
        final user = User.fromJson(response['user']);
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthError(message: 'Data user tidak ditemukan'));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  void _onLogoutRequested(
      AuthLogoutRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());
    try {
      await _authService.logout();
      emit(AuthUnauthenticated());
    } catch (e) {
      // Even if logout fails, clear local state
      emit(AuthUnauthenticated());
    }
  }

  void _onPasswordResetRequested(
      AuthPasswordResetRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());
    try {
      await _authService.resetPassword(event.email);
      emit(AuthPasswordResetSent(email: event.email));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }
}