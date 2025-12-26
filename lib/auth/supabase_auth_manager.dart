import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bento_board/auth/auth_manager.dart';
import 'package:bento_board/models/user.dart' as app_model;
import 'package:bento_board/services/user_service.dart';
import 'package:bento_board/supabase/supabase_config.dart';
import 'package:flutter/material.dart';
import 'package:bento_board/utils/web_redirect.dart' as web_redirect;

class SupabaseAuthManager implements AuthManager {
  final UserService _userService = UserService();

  @override
  Stream<String?> get authStateChanges =>
      SupabaseConfig.auth.onAuthStateChange.map((e) => e.session?.user.id);

  @override
  String? get currentUserId => SupabaseConfig.auth.currentUser?.id;

  @override
  Future<app_model.User?> signInWithGoogle(BuildContext context) async {
    try {
      // 1. Build authorize URL
      final baseAuthorize = '${SupabaseConfig.supabaseUrl}/auth/v1/authorize?provider=google';

      if (kIsWeb) {
        // Web: redirect directly to the authorize URL (as requested)
        debugPrint('Redirecting browser to: $baseAuthorize');
        await web_redirect.redirectTo(baseAuthorize);
        return null; // Full page navigation occurs
      }

      // Mobile: open authorize URL in external browser with deep link callback
      final authorizeUrl = '$baseAuthorize&redirect_to=${Uri.encodeComponent(SupabaseConfig.mobileRedirectUri)}';
      debugPrint('Launching external Google OAuth: $authorizeUrl');

      // 2. Prepare to wait for the session to establish once user returns
      final completer = Completer<app_model.User?>();
      late final StreamSubscription<AuthState> sub;
      sub = SupabaseConfig.auth.onAuthStateChange.listen((data) async {
        final session = data.session;
        if (session != null && !completer.isCompleted) {
          try {
            final user = await _ensureCurrentUserProfile();
            completer.complete(user);
          } catch (e) {
            completer.completeError(e);
          } finally {
            await sub.cancel();
          }
        }
      });

      await web_redirect.redirectTo(authorizeUrl);
      return completer.future;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      rethrow; // Let the UI handle the error display
    }
  }

  /// Extracted profile logic to be reusable
  Future<app_model.User?> _ensureCurrentUserProfile() async {
    final sUser = SupabaseConfig.auth.currentUser;
    if (sUser == null) return null;

    // A. Try Edge Function (Canonical source)
    try {
      final viaEdge = await _ensureProfileViaEdge();
      if (viaEdge != null) return viaEdge;
    } catch (e) {
      debugPrint('Edge profile sync failed, falling back to client: $e');
    }

    // B. Fallback to Client-side creation
    return _ensureProfileAndBackfill(
      userId: sUser.id,
      email: sUser.email,
      defaultName: sUser.userMetadata?['full_name']?.toString() ?? 
                   sUser.email?.split('@')[0] ?? 
                   'New Player',
    );
  }

  Future<app_model.User?> _ensureProfileViaEdge() async {
    final resp = await SupabaseConfig.client.functions.invoke('ensure_user_profile');
    if (resp.status != 200) return null;
    
    final data = resp.data as Map<String, dynamic>?;
    if (data == null || data['ok'] != true || data['user'] == null) return null;
    
    return app_model.User.fromJson(Map<String, dynamic>.from(data['user']));
  }

  Future<app_model.User> _ensureProfileAndBackfill({
    required String userId,
    String? email,
    required String defaultName,
  }) async {
    // Check if user exists in your public table
    final existing = await _userService.getUserById(userId);

    if (existing != null) {
      // Update email if missing
      if ((existing.email == null || existing.email!.isEmpty) && 
          (email != null && email.isNotEmpty)) {
        await _userService.updateUser(userId, {'email': email});
        return existing.copyWith(email: email);
      }
      return existing;
    }

    // Create new user
    final newUser = app_model.User(
      id: userId,
      name: defaultName,
      role: 'PLAYER',
      avatar: '⚽',
      level: 0,
      badge: '',
      walletBalance: 0,
      followersCount: 0,
      distance: 0.0,
      email: email,
    );
    
    await _userService.createUser(newUser);
    return newUser;
  }

  @override
  Future<dynamic> signOut() async {
    await SupabaseConfig.auth.signOut();
    return null;
  }

  // ===== Implementations required by AuthManager =====

  @override
  Future<app_model.User?> ensureCurrentUserProfile() => _ensureCurrentUserProfile();

  @override
  Future<dynamic> deleteUser(BuildContext context) async {
    final userId = currentUserId;
    if (userId == null) return null;
    try {
      await _userService.deleteUser(userId);
    } catch (e) {
      debugPrint('Failed to delete user data: $e');
    }
    // Note: Deleting the auth user requires service role or server-side function.
    // For client, we sign out to complete the flow.
    await signOut();
    return null;
  }

  @override
  Future<dynamic> updateEmail({required String email, required BuildContext context}) async {
    try {
      final response = await SupabaseConfig.auth.updateUser(UserAttributes(email: email));
      if (response.user == null) {
        debugPrint('updateEmail: No user returned from auth.updateUser');
      }
      final userId = currentUserId;
      if (userId != null) {
        await _userService.updateUser(userId, {'email': email});
      }
      return response.user;
    } catch (e) {
      debugPrint('Failed to update email: $e');
      rethrow;
    }
  }

  @override
  Future<dynamic> resetPassword({required String email, required BuildContext context}) async {
    try {
      // Even though Google OAuth accounts typically don't use passwords, implement gracefully.
      await SupabaseConfig.auth.resetPasswordForEmail(email, redirectTo: kIsWeb ? null : SupabaseConfig.mobileRedirectUri);
      return null;
    } catch (e) {
      debugPrint('Failed to initiate password reset: $e');
      rethrow;
    }
  }
}