import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/harvest.dart';
import '../models/tree.dart';

class TreeRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Tree>> fetchTrees({TreeStatus? status}) async {
    var query = _client.from('trees').select();
    if (status != null) {
      query = query.eq('status', status.name);
    }
    final rows = await query.order('created_at', ascending: false);
    return rows.map(Tree.fromJson).toList();
  }

  Future<Tree> fetchTree(String id) async {
    final row = await _client.from('trees').select().eq('id', id).single();
    return Tree.fromJson(row);
  }

  Future<void> createTree({
    required TreeStatus status,
    required String fruitType,
    required double latitude,
    required double longitude,
    String? description,
    String? harvestPeriod,
  }) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('trees').insert({
      'created_by': userId,
      'status': status.name,
      'fruit_type': fruitType,
      'description': description,
      'harvest_period': harvestPeriod,
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  Future<List<HarvestEvent>> fetchHarvestEvents(String treeId) async {
    final rows = await _client
        .from('harvest_events')
        .select()
        .eq('tree_id', treeId)
        .order('starts_at');
    return rows.map(HarvestEvent.fromJson).toList();
  }

  Future<void> createHarvestEvent({
    required String treeId,
    required DateTime startsAt,
    required DateTime endsAt,
    int maxParticipants = 10,
    String? notes,
  }) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('harvest_events').insert({
      'tree_id': treeId,
      'organizer': userId,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt.toIso8601String(),
      'max_participants': maxParticipants,
      'notes': notes,
    });
  }

  Future<void> joinHarvestEvent(String eventId) async {
    final userId = _client.auth.currentUser!.id;
    await _client
        .from('harvest_participations')
        .insert({'event_id': eventId, 'user_id': userId});
  }

  Future<void> leaveHarvestEvent(String eventId) async {
    final userId = _client.auth.currentUser!.id;
    await _client
        .from('harvest_participations')
        .delete()
        .eq('event_id', eventId)
        .eq('user_id', userId);
  }

  Future<int> participationCount(String eventId) async {
    final rows = await _client
        .from('harvest_participations')
        .select('user_id')
        .eq('event_id', eventId);
    return rows.length;
  }

  Future<bool> isParticipating(String eventId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;
    final rows = await _client
        .from('harvest_participations')
        .select('user_id')
        .eq('event_id', eventId)
        .eq('user_id', userId)
        .limit(1);
    return rows.isNotEmpty;
  }

  Future<void> addReport(String treeId, ReportType type, {String? note}) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('tree_reports').insert({
      'tree_id': treeId,
      'reported_by': userId,
      'report_type': type.name,
      'note': note,
    });
  }

  Future<List<TreeReport>> fetchReports(String treeId) async {
    final rows = await _client
        .from('tree_reports')
        .select()
        .eq('tree_id', treeId)
        .order('created_at', ascending: false)
        .limit(20);
    return rows.map(TreeReport.fromJson).toList();
  }
}
