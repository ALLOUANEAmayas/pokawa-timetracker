import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/schedule_model.dart';
import 'supabase_service.dart';

class ScheduleService {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<List<ScheduleModel>> getSchedulesByDate(DateTime date) async {
    try {
      final dateString = date.toIso8601String().split('T')[0];

      final response = await _supabase
          .from('schedules')
          .select('''
            *,
            employees:employee_id (
              first_name,
              last_name,
              photo_url
            )
          ''')
          .eq('schedule_date', dateString)
          .order('shift_start', ascending: true);

      return (response as List).map((json) {
        final employee = json['employees'];
        return ScheduleModel.fromJson({
          ...json,
          'first_name': employee?['first_name'],
          'last_name': employee?['last_name'],
          'photo_url': employee?['photo_url'],
        });
      }).toList();
    } catch (e) {
      print('Error fetching schedules by date: $e');
      rethrow;
    }
  }

  Future<List<ScheduleModel>> getSchedulesByEmployee(
    String employeeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = _supabase
          .from('schedules')
          .select()
          .eq('employee_id', employeeId);

      if (startDate != null) {
        query = query.gte('schedule_date', startDate.toIso8601String().split('T')[0]);
      }
      if (endDate != null) {
        query = query.lte('schedule_date', endDate.toIso8601String().split('T')[0]);
      }

      final response = await query.order('schedule_date', ascending: true);

      return (response as List)
          .map((json) => ScheduleModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching schedules by employee: $e');
      rethrow;
    }
  }

  Future<List<ScheduleModel>> getSchedulesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabase
          .from('schedules')
          .select('''
            *,
            employees:employee_id (
              first_name,
              last_name,
              photo_url
            )
          ''')
          .gte('schedule_date', startDate.toIso8601String().split('T')[0])
          .lte('schedule_date', endDate.toIso8601String().split('T')[0])
          .order('schedule_date', ascending: true)
          .order('shift_start', ascending: true);

      return (response as List).map((json) {
        final employee = json['employees'];
        return ScheduleModel.fromJson({
          ...json,
          'first_name': employee?['first_name'],
          'last_name': employee?['last_name'],
          'photo_url': employee?['photo_url'],
        });
      }).toList();
    } catch (e) {
      print('Error fetching schedules by date range: $e');
      rethrow;
    }
  }

  Future<ScheduleModel> createSchedule({
    required String employeeId,
    required DateTime scheduleDate,
    required DateTime shiftStart,
    required DateTime shiftEnd,
    String? position,
    String? notes,
    bool isPublished = false,
    String? createdBy,
  }) async {
    try {
      final data = {
        'employee_id': employeeId,
        'schedule_date': scheduleDate.toIso8601String().split('T')[0],
        'shift_start': '${shiftStart.hour.toString().padLeft(2, '0')}:${shiftStart.minute.toString().padLeft(2, '0')}',
        'shift_end': '${shiftEnd.hour.toString().padLeft(2, '0')}:${shiftEnd.minute.toString().padLeft(2, '0')}',
        'position': position,
        'notes': notes,
        'is_published': isPublished,
        'created_by': createdBy,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('schedules')
          .insert(data)
          .select()
          .single();

      return ScheduleModel.fromJson(response);
    } catch (e) {
      print('Error creating schedule: $e');
      rethrow;
    }
  }

  Future<ScheduleModel> updateSchedule(String id, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('schedules')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return ScheduleModel.fromJson(response);
    } catch (e) {
      print('Error updating schedule: $e');
      rethrow;
    }
  }

  Future<void> deleteSchedule(String id) async {
    try {
      await _supabase.from('schedules').delete().eq('id', id);
    } catch (e) {
      print('Error deleting schedule: $e');
      rethrow;
    }
  }

  Future<void> publishSchedule(String id) async {
    try {
      await _supabase
          .from('schedules')
          .update({
            'is_published': true,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    } catch (e) {
      print('Error publishing schedule: $e');
      rethrow;
    }
  }

  Future<void> publishSchedulesForWeek(DateTime weekStart) async {
    try {
      final weekEnd = weekStart.add(Duration(days: 7));

      await _supabase
          .from('schedules')
          .update({
            'is_published': true,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .gte('schedule_date', weekStart.toIso8601String().split('T')[0])
          .lt('schedule_date', weekEnd.toIso8601String().split('T')[0]);
    } catch (e) {
      print('Error publishing schedules for week: $e');
      rethrow;
    }
  }
}
