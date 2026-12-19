import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_repository.dart';

enum AuthStatus { signedOut, signedIn, submitting }

class AuthStateData {
  const AuthStateData({
    required this.status,
    this.user,
    this.message,
  });

  final AuthStatus status;
  final User? user;
  final String? message;
}

class AuthCubit extends Cubit<AuthStateData> {
  AuthCubit(this._repository)
      : super(AuthStateData(
          status: _repository.currentUser == null
              ? AuthStatus.signedOut
              : AuthStatus.signedIn,
          user: _repository.currentUser,
        )) {
    _subscription = _repository.authStateChanges.listen((event) {
      final user = event.session?.user;
      emit(AuthStateData(
        status: user == null ? AuthStatus.signedOut : AuthStatus.signedIn,
        user: user,
      ));
    });
  }

  final AuthRepository _repository;
  StreamSubscription<AuthState>? _subscription;

  Future<void> signIn(String email, String password) async {
    emit(const AuthStateData(status: AuthStatus.submitting));
    try {
      await _repository.signIn(email: email, password: password);
    } on AuthException catch (error) {
      emit(AuthStateData(status: AuthStatus.signedOut, message: error.message));
    } catch (_) {
      emit(const AuthStateData(
        status: AuthStatus.signedOut,
        message: 'Sign-in failed. Check your connection and try again.',
      ));
    }
  }

  Future<void> signUp(
    String email,
    String password,
    String displayName,
  ) async {
    emit(const AuthStateData(status: AuthStatus.submitting));
    try {
      await _repository.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      final user = _repository.currentUser;
      if (user == null) {
        emit(const AuthStateData(
          status: AuthStatus.signedOut,
          message:
              'Account created. Check your email to confirm, then sign in.',
        ));
      }
    } on AuthException catch (error) {
      emit(AuthStateData(status: AuthStatus.signedOut, message: error.message));
    } catch (_) {
      emit(const AuthStateData(
        status: AuthStatus.signedOut,
        message: 'Registration failed. Check your connection and try again.',
      ));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _repository.resetPassword(email);
      emit(const AuthStateData(
          status: AuthStatus.signedOut,
          message: 'Password reset email sent. Check your inbox.'));
    } on AuthException catch (error) {
      emit(AuthStateData(status: AuthStatus.signedOut, message: error.message));
    } catch (_) {
      emit(const AuthStateData(
          status: AuthStatus.signedOut,
          message: 'Could not send reset email. Try again.'));
    }
  }

  Future<void> signOut() => _repository.signOut();

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
