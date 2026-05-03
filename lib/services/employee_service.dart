import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/employee_model.dart';
import 'supabase_service.dart';

class EmployeeService {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<List<EmployeeModel>> getAllEmployees() async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EmployeeModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching employees: $e');
      rethrow;
    }
  }

  Future<List<EmployeeModel>> getActiveEmployees() async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .eq('employment_status', 'active')
          .order('first_name', ascending: true);

      return (response as List)
          .map((json) => EmployeeModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching active employees: $e');
      rethrow;
    }
  }

  Future<EmployeeModel?> getEmployeeById(String id) async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .eq('id', id)
          .single();

      return EmployeeModel.fromJson(response);
    } catch (e) {
      print('Error fetching employee: $e');
      return null;
    }
  }

  Future<EmployeeModel?> getEmployeeByEmployeeId(String employeeId) async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .eq('employee_id', employeeId)
          .single();

      return EmployeeModel.fromJson(response);
    } catch (e) {
      print('Error fetching employee by employee_id: $e');
      return null;
    }
  }

  Future<EmployeeModel?> authenticateWithPin(String employeeId, String pin) async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .eq('employee_id', employeeId)
          .eq('pin_code', pin)
          .eq('employment_status', 'active')
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return EmployeeModel.fromJson(response);
    } catch (e) {
      print('Error authenticating with PIN: $e');
      return null;
    }
  }

  Future<List<EmployeeModel>> searchEmployees(String query) async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .or('first_name.ilike.%$query%,last_name.ilike.%$query%,employee_id.ilike.%$query%')
          .order('first_name', ascending: true);

      return (response as List)
          .map((json) => EmployeeModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error searching employees: $e');
      rethrow;
    }
  }

  Future<List<EmployeeModel>> getEmployeesByRole(String role) async {
    try {
      final response = await _supabase
          .from('employees')
          .select()
          .eq('role', role)
          .eq('employment_status', 'active')
          .order('first_name', ascending: true);

      return (response as List)
          .map((json) => EmployeeModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching employees by role: $e');
      rethrow;
    }
  }

  Future<EmployeeModel> createEmployee(Map<String, dynamic> employeeData) async {
    try {
      employeeData['created_at'] = DateTime.now().toIso8601String();
      employeeData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('employees')
          .insert(employeeData)
          .select()
          .single();

      return EmployeeModel.fromJson(response);
    } catch (e) {
      print('Error creating employee: $e');
      rethrow;
    }
  }

  Future<EmployeeModel> updateEmployee(String id, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('employees')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return EmployeeModel.fromJson(response);
    } catch (e) {
      print('Error updating employee: $e');
      rethrow;
    }
  }

  Future<void> deleteEmployee(String id) async {
    try {
      await _supabase.from('employees').delete().eq('id', id);
    } catch (e) {
      print('Error deleting employee: $e');
      rethrow;
    }
  }

  Future<void> deactivateEmployee(String id) async {
    try {
      await _supabase
          .from('employees')
          .update({'employment_status': 'inactive', 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', id);
    } catch (e) {
      print('Error deactivating employee: $e');
      rethrow;
    }
  }

  Future<String> uploadEmployeePhoto(String employeeId, String filePath) async {
    try {
      final fileName = '$employeeId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final fileBytes = await File(filePath).readAsBytes();

      await _supabase.storage
          .from('employee_photos')
          .uploadBinary(fileName, fileBytes);

      final photoUrl = _supabase.storage
          .from('employee_photos')
          .getPublicUrl(fileName);

      return photoUrl;
    } catch (e) {
      print('Error uploading employee photo: $e');
      rethrow;
    }
  }
}
