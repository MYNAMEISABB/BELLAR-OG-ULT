import 'package:bento_board/models/venue.dart';
import 'package:bento_board/supabase/supabase_config.dart';
import 'package:flutter/foundation.dart';

class VenueService {
  /// Get all venues
  Future<List<Venue>> getAllVenues() async {
    try {
      final data = await SupabaseService.select(
        'venues',
        orderBy: 'name',
        ascending: true,
      );
      
      return data.map((json) => Venue.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching venues: $e');
      return [];
    }
  }

  /// Get venue by ID
  Future<Venue?> getVenueById(String id) async {
    try {
      final data = await SupabaseService.selectSingle(
        'venues',
        filters: {'id': id},
      );
      
      if (data == null) return null;
      return Venue.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching venue: $e');
      return null;
    }
  }

  /// Add a new venue
  Future<Venue> addVenue(Venue venue) async {
    try {
      final result = await SupabaseService.insert('venues', venue.toJson());
      return Venue.fromJson(result.first);
    } catch (e) {
      debugPrint('Error adding venue: $e');
      rethrow;
    }
  }

  /// Update venue
  Future<void> updateVenue(String venueId, Map<String, dynamic> updates) async {
    try {
      await SupabaseService.update(
        'venues',
        {...updates, 'updated_at': DateTime.now().toIso8601String()},
        filters: {'id': venueId},
      );
    } catch (e) {
      debugPrint('Error updating venue: $e');
      rethrow;
    }
  }

  /// Delete venue
  Future<void> deleteVenue(String venueId) async {
    try {
      await SupabaseService.delete('venues', filters: {'id': venueId});
    } catch (e) {
      debugPrint('Error deleting venue: $e');
      rethrow;
    }
  }

  /// Update active sessions count
  Future<void> updateActiveSessions(String venueId, int count) async {
    try {
      await updateVenue(venueId, {'active_sessions': count});
    } catch (e) {
      debugPrint('Error updating active sessions: $e');
      rethrow;
    }
  }
}
