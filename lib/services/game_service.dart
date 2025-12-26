import 'package:bento_board/models/game.dart';
import 'package:bento_board/supabase/supabase_config.dart';
import 'package:flutter/foundation.dart';

class GameService {
  /// Get all games
  Future<List<Game>> getAllGames() async {
    try {
      final data = await SupabaseService.select(
        'games',
        orderBy: 'date_time',
        ascending: true,
      );
      
      return data.map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching games: $e');
      return [];
    }
  }

  /// Get games by date
  Future<List<Game>> getGamesByDate(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final data = await SupabaseConfig.client
          .from('games')
          .select()
          .gte('date_time', startOfDay.toIso8601String())
          .lt('date_time', endOfDay.toIso8601String())
          .order('date_time');

      return (data as List).map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching games by date: $e');
      return [];
    }
  }

  /// Get games for a specific user
  Future<List<Game>> getGamesForUser(String userId) async {
    try {
      final data = await SupabaseConfig.client
          .from('games')
          .select()
          .contains('player_ids', [userId])
          .order('date_time');

      return (data as List).map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching user games: $e');
      return [];
    }
  }

  /// Get games for a specific user by date
  Future<List<Game>> getGamesForUserByDate(String userId, DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final data = await SupabaseConfig.client
          .from('games')
          .select()
          .contains('player_ids', [userId])
          .gte('date_time', startOfDay.toIso8601String())
          .lt('date_time', endOfDay.toIso8601String())
          .order('date_time');

      return (data as List).map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching user games by date: $e');
      return [];
    }
  }

  /// Get games by location/venue
  Future<List<Game>> getGamesByLocation(String location) async {
    try {
      final data = await SupabaseService.select(
        'games',
        filters: {'location': location},
        orderBy: 'date_time',
        ascending: true,
      );
      
      return data.map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching games by location: $e');
      return [];
    }
  }

  /// Get game by ID
  Future<Game?> getGameById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(
        'games',
        filters: {'id': id},
      );
      
      if (data == null) return null;
      return Game.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching game: $e');
      return null;
    }
  }

  /// Add a new game
  Future<Game> addGame(Game game) async {
    try {
      final result = await SupabaseService.insert('games', game.toJson());
      return Game.fromJson(result.first);
    } catch (e) {
      debugPrint('Error adding game: $e');
      rethrow;
    }
  }

  /// Join a game
  Future<void> joinGame(String gameId, String userId) async {
    try {
      final game = await getGameById(gameId);
      if (game == null) return;

      if (!game.playerIds.contains(userId) && game.currentPlayers < game.maxPlayers) {
        await SupabaseService.update(
          'games',
          {
            'player_ids': [...game.playerIds, userId],
            'current_players': game.currentPlayers + 1,
            'updated_at': DateTime.now().toIso8601String(),
          },
          filters: {'id': gameId},
        );
      }
    } catch (e) {
      debugPrint('Error joining game: $e');
      rethrow;
    }
  }

  /// Leave a game
  Future<void> leaveGame(String gameId, String userId) async {
    try {
      final game = await getGameById(gameId);
      if (game == null) return;

      if (game.playerIds.contains(userId)) {
        final updatedPlayerIds = game.playerIds.where((id) => id != userId).toList();
        await SupabaseService.update(
          'games',
          {
            'player_ids': updatedPlayerIds,
            'current_players': game.currentPlayers - 1,
            'updated_at': DateTime.now().toIso8601String(),
          },
          filters: {'id': gameId},
        );
      }
    } catch (e) {
      debugPrint('Error leaving game: $e');
      rethrow;
    }
  }

  /// Search games by title
  Future<List<Game>> searchGames(String query) async {
    try {
      final data = await SupabaseConfig.client
          .from('games')
          .select()
          .or('title.ilike.%$query%,category.ilike.%$query%,location.ilike.%$query%')
          .order('date_time');

      return (data as List).map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error searching games: $e');
      return [];
    }
  }

  /// Delete a game
  Future<void> deleteGame(String gameId) async {
    try {
      await SupabaseService.delete('games', filters: {'id': gameId});
    } catch (e) {
      debugPrint('Error deleting game: $e');
      rethrow;
    }
  }
}
