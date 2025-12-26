import 'package:bento_board/models/user.dart';
import 'package:bento_board/supabase/supabase_config.dart';
import 'package:flutter/foundation.dart';

class UserService {
  /// Get user by ID
  Future<User?> getUserById(String userId) async {
    try {
      final data = await SupabaseService.selectSingle(
        'users',
        filters: {'id': userId},
      );
      
      if (data == null) return null;
      return User.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching user: $e');
      return null;
    }
  }

  /// Get current user (assumes auth state is managed elsewhere)
  Future<User?> getCurrentUser() async {
    final userId = SupabaseConfig.auth.currentUser?.id;
    if (userId == null) return null;
    return getUserById(userId);
  }

  /// Create a new user
  Future<User> createUser(User user) async {
    try {
      final result = await SupabaseService.insert('users', user.toJson());
      return User.fromJson(result.first);
    } catch (e) {
      debugPrint('Error creating user: $e');
      rethrow;
    }
  }

  /// Update user profile
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      await SupabaseService.update(
        'users',
        {...updates, 'updated_at': DateTime.now().toIso8601String()},
        filters: {'id': userId},
      );
    } catch (e) {
      debugPrint('Error updating user: $e');
      rethrow;
    }
  }

  /// Update wallet balance
  Future<void> updateWallet(String userId, int amount) async {
    try {
      final user = await getUserById(userId);
      if (user != null) {
        await updateUser(userId, {
          'wallet_balance': user.walletBalance + amount,
        });
      }
    } catch (e) {
      debugPrint('Error updating wallet: $e');
      rethrow;
    }
  }

  /// Update profile details
  Future<void> updateProfile({
    required String userId,
    required String name,
    required String role,
  }) async {
    try {
      await updateUser(userId, {
        'name': name,
        'role': role,
      });
    } catch (e) {
      debugPrint('Error updating profile: $e');
      rethrow;
    }
  }

  /// Update avatar
  Future<void> updateAvatar(String userId, String avatar) async {
    try {
      await updateUser(userId, {'avatar': avatar});
    } catch (e) {
      debugPrint('Error updating avatar: $e');
      rethrow;
    }
  }

  /// Get nearby players
  Future<List<User>> getNearbyPlayers() async {
    try {
      final data = await SupabaseService.select(
        'users',
        orderBy: 'created_at',
        ascending: false,
        limit: 20,
      );
      
      return data.map((json) => User.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching nearby players: $e');
      return [];
    }
  }

  /// Follow a user (increments followers count)
  Future<void> followUser(String currentUserId, String targetUserId) async {
    try {
      // Increment target user's followers count
      final targetUser = await getUserById(targetUserId);
      if (targetUser != null) {
        await updateUser(targetUserId, {
          'followers_count': targetUser.followersCount + 1,
        });
      }

      // Optionally increment current user's following count (if you add that field)
      final currentUser = await getUserById(currentUserId);
      if (currentUser != null) {
        await updateUser(currentUserId, {
          'followers_count': currentUser.followersCount + 1,
        });
      }
    } catch (e) {
      debugPrint('Error following user: $e');
      rethrow;
    }
  }

  /// Delete user
  Future<void> deleteUser(String userId) async {
    try {
      await SupabaseService.delete('users', filters: {'id': userId});
    } catch (e) {
      debugPrint('Error deleting user: $e');
      rethrow;
    }
  }

  /// Search users by name
  Future<List<User>> searchUsersByName(String query) async {
    try {
      final data = await SupabaseConfig.client
          .from('users')
          .select()
          .ilike('name', '%$query%')
          .order('name')
          .limit(20);

      return (data as List).map((json) => User.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error searching users: $e');
      return [];
    }
  }
}
