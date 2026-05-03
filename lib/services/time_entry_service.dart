import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/time_entry_model.dart';
import 'supabase_service.dart';

class TimeEntryService {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<TimeEntryModel> clockIn({
    required String employeeId,
    double? locationLat,
    double? locationLng,
    String? locationAddress,
    String? photoUrl,
  }) async {
    try {
      final data = {
        'employee_id': employeeId,
        'clock_in': DateTime.now().toIso8601String(),
        'status': 'clocked_in',
        'location_lat': locationLat,
        'location_lng': locationLng,
        'location_address': locationAddress,
        'clock_in_photo_url': photoUrl,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('time_entries')
          .insert(data)
          .select()
          .single();

      return TimeEntryModel.fromJson(response);
    } catch (e) {
      print('Error clocking in: $e');
      rethrow;
    }
  }

  Future<TimeEntryModel> clockOut({
    required String timeEntryId,
    String? photoUrl,
  }) async {
    try {
      final data = {
        'clock_out': DateTime.now().toIso8601String(),
        'status': 'clocked_out',
        'clock_out_photo_url': photoUrl,
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('time_entries')
          .update(data)
          .eq('id', timeEntryId)
          .select()
          .single();

      return TimeEntryModel.fromJson(response);
    } catch (e) {
      print('Error clocking out: $e');
      rethrow;
    }
  }

  Future<TimeEntryModel> startBreak(String timeEntryId) async {
    try {
      final data = {
        'break_start': DateTime.now().toIso8601String(),
        'status': 'on_break',
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('time_entries')
          .update(data)
          .eq('id', timeEntryId)
          .select()
          .single();

      return TimeEntryModel.fromJson(response);
    } catch (e) {
      print('Error starting break: $e');
      rethrow;
    }
  }

  Future<TimeEntryModel> endBreak(String timeEntryId) async {
    try {
      final currentEntry = await getTimeEntryById(timeEntryId);
      if (currentEntry == null || currentEntry.breakStart == null) {
        throw Exception('No active break found');
      }

      final breakDuration = DateTime.now().difference(currentEntry.breakStart!).inMinutes;
      final totalBreakDuration = currentEntry.breakDuration + breakDuration;

      final data = {
        'break_end': DateTime.now().toIso8601String(),
        'break_duration': totalBreakDuration,
        'status': 'clocked_in',
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('time_entries')
          .update(data)
          .eq('id', timeEntryId)
          .select()
          .single();

      return TimeEntryModel.fromJson(response);
    } catch (e) {
      print('Error ending break: $e');
      rethrow;
    }
  }

  Future<TimeEntryModel?> getCurrentTimeEntry(String employeeId) async {
    try {
      final response = await _supabase
          .from('time_entries')
          .select()
          .eq('employee_id', employeeId)
          .or('status.eq.clocked_in,status.eq.on_break')
          .order('clock_in', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return TimeEntryModel.fromJson(response);
    } catch (e) {
      print('Error getting current time entry: $e');
      return null;
    }
  }

  Future<TimeEntryModel?> getTimeEntryById(String id) async {
    try {
      final response = await _supabase
          .from('time_entries')
          .select()
          .eq('id', id)
          .single();

      return TimeEntryModel.fromJson(response);
    } catch (e) {
      print('Error fetching time entry: $e');
      return null;
    }
  }

  Future<List<TimeEntryModel>> getTodaysTimeEntries() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(Duration(days: 1));

      final response = await _supabase
          .from('todays_time_entries')
          .select();

      return (response as List)
          .map((json) => TimeEntryModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching today\'s time entries: $e');
      rethrow;
    }
  }

  Future<List<TimeEntryModel>> getTimeEntriesByEmployee(
    String employeeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = _supabase
          .from('time_entries')
          .select()
          .eq('employee_id', employeeId);

      if (startDate != null) {
        query = query.gte('clock_in', startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.lte('clock_in', endDate.toIso8601String());
      }

      final response = await query.order('clock_in', ascending: false);

      return (response as List)
          .map((json) => TimeEntryModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching time entries by employee: $e');
      rethrow;
    }
  }

  Future<List<TimeEntryModel>> getTimeEntriesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabase
          .from('time_entries')
          .select('''
            *,
            employees:employee_id (
              first_name,
              last_name,
              employee_id,
              photo_url,
              position
            )
          ''')
          .gte('clock_in', startDate.toIso8601String())
          .lte('clock_in', endDate.toIso8601String())
          .order('clock_in', ascending: false);

      return (response as List).map((json) {
        final employee = json['employees'];
        return TimeEntryModel.fromJson({
          ...json,
          'first_name': employee?['first_name'],
          'last_name': employee?['last_name'],
          'photo_url': employee?['photo_url'],
          'position': employee?['position'],
        });
      }).toList();
    } catch (e) {
      print('Error fetching time entries by date range: $e');
      rethrow;
    }
  }

  Future<TimeEntryModel> createManualEntry({
    required String employeeId,
    required DateTime clockIn,
    required DateTime clockOut,
    String? notes,
    required String approvedBy,
  }) async {
    try {
      final data = {
        'employee_id': employeeId,
        'clock_in': clockIn.toIso8601String(),
        'clock_out': clockOut.toIso8601String(),
        'status': 'clocked_out',
        'notes': notes,
        'is_manual': true,
        'approved_by': approvedBy,
        'approved_at': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('time_entries')
          .insert(data)
          .select()
          .single();

      return TimeEntryModel.fromJson(response);
    } catch (e) {
      print('Error creating manual entry: $e');
      rethrow;
    }
  }

  Future<void> deleteTimeEntry(String id) async {
    try {
      await _supabase.from('time_entries').delete().eq('id', id);
    } catch (e) {
      print('Error deleting time entry: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getDailyStats(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(Duration(days: 1));

      final response = await _supabase
          .from('time_entries')
          .select()
          .gte('clock_in', startOfDay.toIso8601String())
          .lt('clock_in', endOfDay.toIso8601String());

      final entries = (response as List)
          .map((json) => TimeEntryModel.fromJson(json))
          .toList();

      final totalEmployees = entries.map((e) => e.employeeId).toSet().length;
      final clockedIn = entries.where((e) => e.status == 'clocked_in' || e.status == 'on_break').length;
      final totalHours = entries
          .where((e) => e.totalHours != null)
          .fold<double>(0, (sum, e) => sum + (e.totalHours ?? 0));

      return {
        'total_employees': totalEmployees,
        'clocked_in': clockedIn,
        'clocked_out': totalEmployees - clockedIn,
        'total_hours': totalHours,
      };
    } catch (e) {
      print('Error fetching daily stats: $e');
      rethrow;
    }
  }
}
