import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:loyiha/core/constants.dart';
import 'package:loyiha/data/services/supabase_service.dart';

class AuthRepository {
  User? get currentUser => SupabaseService.currentUser;

  Stream<AuthState> get authStateChanges => SupabaseService.auth.onAuthStateChange;

  // ... (oldingi importlar)

  Future<AuthResponse> signInWithEmail(String email, String password) async {
    try {
      return await SupabaseService.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      // Supabase'dan kelayotgan aniq xatolik (masalan: noto'g'ri parol)
      throw e.message;
    } catch (e) {
      throw 'Kutilmagan xatolik yuz berdi';
    }
  }

  Future<AuthResponse> signUpWithEmail(String email, String password, String username) async {
    try {
      final response = await SupabaseService.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> signInWithGoogle() async {
    try {
      // Configuration for Google Sign-In
      final googleSignIn = GoogleSignIn(
        clientId: AppConstants.googleWebClientId,
      );
      
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Google Sign-In canceled by user.');
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('No ID Token found.');
      }

      return await SupabaseService.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await SupabaseService.auth.resetPasswordForEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await SupabaseService.auth.signOut();
      try {
        final googleSignIn = GoogleSignIn(
          clientId: AppConstants.googleWebClientId,
        );
        if (await googleSignIn.isSignedIn()) {
          await googleSignIn.signOut();
        }
      } catch (_) {}
    } catch (e) {
      rethrow;
    }
  }
}
