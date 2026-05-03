import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/time_entry_service.dart';
import '../../services/employee_service.dart';
import '../../models/time_entry_model.dart';
import '../../models/employee_model.dart';

class TimeReportsDB extends StatefulWidget {
  const TimeReportsDB({Key? key}) : super(key: key);

  @override
  State<TimeReportsDB> createState() => _TimeReportsDBState();
}

class _TimeReportsDBState extends State<TimeReportsDB> {
  final TimeEntryService _timeEntryService = TimeEntryService();
  final EmployeeService _employeeService = EmployeeService();

  bool _isLoading = true;
  List<TimeEntryModel> _timeEntries = [];
  List<EmployeeModel> _employees = [];
  String? _selectedEmployeeId;

  DateTime _startDate = DateTime.now().subtract(Duration(days: 7));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final employees = await _employeeService.getActiveEmployees();
      await _loadTimeEntries();

      setState(() {
        _employees = employees;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _loadTimeEntries() async {
    try {
      List<TimeEntryModel> entries;

      if (_selectedEmployeeId != null) {
        entries = await _timeEntryService.getTimeEntriesByEmployee(
          _selectedEmployeeId!,
          startDate: _startDate,
          endDate: _endDate,
        );
      } else {
        entries = await _timeEntryService.getTimeEntriesByDateRange(
          startDate: _startDate,
          endDate: _endDate,
        );
      }

      setState(() {
        _timeEntries = entries;
      });
    } catch (e) {
      print('Error loading time entries: $e');
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      await _loadTimeEntries();
    }
  }

  double _calculateTotalHours() {
    return _timeEntries
        .where((e) => e.totalHours != null)
        .fold(0.0, (sum, e) => sum + (e.totalHours ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final totalHours = _calculateTotalHours();

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      appBar: AppBar(
        title: Text('Rapports de temps'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    children: [
                      // Date Range Selector
                      InkWell(
                        onTap: _selectDateRange,
                        child: Container(
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.lightTheme.colorScheme.outline,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.calendar_today),
                                  SizedBox(width: 2.w),
                                  Text(
                                    '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
                                    style: AppTheme
                                        .lightTheme.textTheme.titleSmall,
                                  ),
                                ],
                              ),
                              Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // Employee Filter
                      DropdownButtonFormField<String?>(
                        value: _selectedEmployeeId,
                        decoration: InputDecoration(
                          labelText: 'Filtrer par employé',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: AppTheme.lightTheme.colorScheme.surface,
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Tous les employés'),
                          ),
                          ..._employees.map((employee) {
                            return DropdownMenuItem<String>(
                              value: employee.id,
                              child: Text(employee.fullName),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedEmployeeId = value;
                          });
                          _loadTimeEntries();
                        },
                      ),

                      SizedBox(height: 2.h),

                      // Summary Stats
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Total heures',
                              '${totalHours.toStringAsFixed(1)}h',
                              Icons.access_time,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: _buildStatCard(
                              'Entrées',
                              '${_timeEntries.length}',
                              Icons.receipt_long,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 2.h),

                // Time Entries List
                Expanded(
                  child: _timeEntries.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 64,
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Aucune entrée trouvée',
                                style:
                                    AppTheme.lightTheme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          itemCount: _timeEntries.length,
                          itemBuilder: (context, index) {
                            final entry = _timeEntries[index];
                            return _buildTimeEntryCard(entry);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.lightTheme.colorScheme.primary),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeEntryCard(TimeEntryModel entry) {
    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: entry.employeePhotoUrl != null
                      ? NetworkImage(entry.employeePhotoUrl!)
                      : null,
                  child: entry.employeePhotoUrl == null
                      ? Icon(Icons.person)
                      : null,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.employeeFullName,
                        style: AppTheme.lightTheme.textTheme.titleMedium,
                      ),
                      Text(
                        entry.employeePosition ?? 'Employé',
                        style: AppTheme.lightTheme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: _getStatusColor(entry.status),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getStatusText(entry.status),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoColumn(
                  'Entrée',
                  _formatTime(entry.clockIn),
                ),
                _buildInfoColumn(
                  'Sortie',
                  entry.clockOut != null
                      ? _formatTime(entry.clockOut!)
                      : '---',
                ),
                _buildInfoColumn(
                  'Heures',
                  entry.totalHours != null
                      ? '${entry.totalHours!.toStringAsFixed(1)}h'
                      : '---',
                ),
              ],
            ),
            if (entry.locationAddress != null) ...[
              SizedBox(height: 1.h),
              Row(
                children: [
                  Icon(Icons.location_on,
                      size: 16,
                      color:
                          AppTheme.lightTheme.colorScheme.onSurfaceVariant),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Text(
                      entry.locationAddress!,
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'clocked_in':
        return Colors.green;
      case 'on_break':
        return Colors.orange;
      case 'clocked_out':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'clocked_in':
        return 'Pointé';
      case 'on_break':
        return 'Pause';
      case 'clocked_out':
        return 'Sorti';
      default:
        return status;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
