import 'package:flutter/material.dart';
import 'package:bento_board/models/user.dart' as app_model;

/// Contract for authentication operations used by the app.
/// Implementations should provide Google OAuth sign-in and basic profile helpers.
abstract class AuthManager {
  /// Stream of the current authenticated user id (or null when signed out).
  Stream<String?> get authStateChanges;

  /// Convenience accessor for the current authenticated user id.
  String? get currentUserId;

  /// Starts Google OAuth sign-in. Returns the ensured application User when available.
  Future<app_model.User?> signInWithGoogle(BuildContext context);

  /// Ensures an application profile exists for the current auth user.
  Future<app_model.User?> ensureCurrentUserProfile();

  /// Signs the current user out.
  Future<dynamic> signOut();

  /// Initiates account deletion flow (may require server-side support).
  Future<dynamic> deleteUser(BuildContext context);

  /// Updates the email of the current user, and mirrors it in the profile.
  Future<dynamic> updateEmail({required String email, required BuildContext context});

  /// Sends a password reset email, if applicable for the provider.
  Future<dynamic> resetPassword({required String email, required BuildContext context});
}