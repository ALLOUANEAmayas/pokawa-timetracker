import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_export.dart';
import '../../services/employee_service.dart';
import '../../services/time_entry_service.dart';
import '../../models/employee_model.dart';
import '../../models/time_entry_model.dart';
import './widgets/clock_button_widget.dart';
import './widgets/clock_status_widget.dart';
import './widgets/location_widget.dart';

class EmployeeClockInOutDB extends StatefulWidget {
  const EmployeeClockInOutDB({Key? key}) : super(key: key);

  @override
  State<EmployeeClockInOutDB> createState() => _EmployeeClockInOutDBState();
}

class _EmployeeClockInOutDBState extends State<EmployeeClockInOutDB> {
  final EmployeeService _employeeService = EmployeeService();
  final TimeEntryService _timeEntryService = TimeEntryService();

  // Employee data
  EmployeeModel? _currentEmployee;
  TimeEntryModel? _currentTimeEntry;

  // Mock restaurant location
  final Map<String, dynamic> restaurantLocation = {
    "name": "POKAWA - République",
    "address": "15 Boulevard Saint-Martin, 75003 Paris",
    "latitude": 48.8676,
    "longitude": 2.3608,
    "radius": 100,
  };

  // Clock state
  bool _isClockedIn = false;
  bool _isOnBreak = false;
  bool _isLoading = false;
  DateTime? _clockInTime;
  DateTime? _breakStartTime;

  // Location state
  String _currentLocation = "Localisation en cours...";
  double _locationAccuracy = 0.0;
  bool _isLocationValid = false;
  bool _isLoadingLocation = true;

  // Photo verification
  XFile? _capturedPhoto;
  bool _isPhotoRequired = false;

  // Current time
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
    _initializeScreen();
    _startTimeUpdater();
  }

  Future<void> _loadEmployeeData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final employeeId = prefs.getString('employee_id');

      if (employeeId != null) {
        final employee = await _employeeService.getEmployeeById(employeeId);
        if (employee != null) {
          setState(() {
            _currentEmployee = employee;
          });
          await _checkCurrentTimeEntry();
        }
      }
    } catch (e) {
      print('Error loading employee data: $e');
    }
  }

  Future<void> _checkCurrentTimeEntry() async {
    if (_currentEmployee == null) return;

    try {
      final currentEntry =
          await _timeEntryService.getCurrentTimeEntry(_currentEmployee!.id);

      if (currentEntry != null) {
        setState(() {
          _currentTimeEntry = currentEntry;
          _isClockedIn = true;
          _clockInTime = currentEntry.clockIn;
          _isOnBreak = currentEntry.status == 'on_break';
          if (_isOnBreak) {
            _breakStartTime = currentEntry.breakStart;
          }
        });
      }
    } catch (e) {
      print('Error checking current time entry: $e');
    }
  }

  void _initializeScreen() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _currentLocation = restaurantLocation["name"];
          _locationAccuracy = 15.0;
          _isLocationValid = true;
          _isLoadingLocation = false;
        });
      }
    });
  }

  void _startTimeUpdater() {
    Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now())
        .listen((time) {
      if (mounted) {
        setState(() {
          _currentTime = time;
        });
      }
    });
  }

  Future<void> _handleClockInOut() async {
    if (_isLoading || _currentEmployee == null) return;

    if (!_isLocationValid) {
      _showErrorMessage('Vous devez être sur le lieu de travail pour pointer');
      return;
    }

    if (_isPhotoRequired && _capturedPhoto == null && !_isClockedIn) {
      _showErrorMessage('Une photo de vérification est requise');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isClockedIn) {
        if (_currentTimeEntry != null) {
          final updatedEntry =
              await _timeEntryService.clockOut(timeEntryId: _currentTimeEntry!.id);

          setState(() {
            _isClockedIn = false;
            _isOnBreak = false;
            _clockInTime = null;
            _breakStartTime = null;
            _currentTimeEntry = null;
            _capturedPhoto = null;
            _isLoading = false;
          });

          _showSuccessMessage('Pointage de sortie enregistré avec succès');

          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.pushReplacementNamed(context, AppRoutes.dashboardOverview);
            }
          });
        }
      } else {
        final newEntry = await _timeEntryService.clockIn(
          employeeId: _currentEmployee!.id,
          locationLat: restaurantLocation["latitude"],
          locationLng: restaurantLocation["longitude"],
          locationAddress: restaurantLocation["address"],
        );

        setState(() {
          _isClockedIn = true;
          _clockInTime = newEntry.clockIn;
          _currentTimeEntry = newEntry;
          _isLoading = false;
        });

        _showSuccessMessage('Pointage d\'entrée enregistré avec succès');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('Erreur: $e');
    }
  }

  Future<void> _handleBreakToggle() async {
    if (_isLoading || !_isClockedIn || _currentTimeEntry == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isOnBreak) {
        final updatedEntry =
            await _timeEntryService.endBreak(_currentTimeEntry!.id);

        setState(() {
          _isOnBreak = false;
          _breakStartTime = null;
          _currentTimeEntry = updatedEntry;
          _isLoading = false;
        });

        _showSuccessMessage('Pause terminée');
      } else {
        final updatedEntry =
            await _timeEntryService.startBreak(_currentTimeEntry!.id);

        setState(() {
          _isOnBreak = true;
          _breakStartTime = DateTime.now();
          _currentTimeEntry = updatedEntry;
          _isLoading = false;
        });

        _showSuccessMessage('Pause commencée');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('Erreur: $e');
    }
  }

  void _showSuccessMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  void _showErrorMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
    HapticFeedback.mediumImpact();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (_currentEmployee == null) {
      return Scaffold(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      appBar: AppBar(
        title: Text('Pointage'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                      backgroundImage: _currentEmployee!.photoUrl != null
                          ? NetworkImage(_currentEmployee!.photoUrl!)
                          : null,
                      child: _currentEmployee!.photoUrl == null
                          ? Text(
                              _currentEmployee!.firstName[0].toUpperCase(),
                              style: TextStyle(fontSize: 32, color: Colors.white),
                            )
                          : null,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      _currentEmployee!.fullName,
                      style: AppTheme.lightTheme.textTheme.titleLarge,
                    ),
                    Text(
                      _currentEmployee!.position ?? _currentEmployee!.role,
                      style: AppTheme.lightTheme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Current Time
              Center(
                child: Column(
                  children: [
                    Text(
                      'Heure actuelle',
                      style: AppTheme.lightTheme.textTheme.titleSmall,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      '${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}:${_currentTime.second.toString().padLeft(2, '0')}',
                      style: AppTheme.lightTheme.textTheme.displayMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Location Widget
              LocationWidget(
                locationName: _currentLocation ?? 'Localisation en cours...',
                accuracy: _locationAccuracy,
                isLocationValid: _isLocationValid,
                isLoadingLocation: _isLoadingLocation,
              ),

              SizedBox(height: 3.h),

              // Clock Status
              if (_isClockedIn)
                ClockStatusWidget(
                  isClockedIn: _isClockedIn,
                  clockInTime: _clockInTime,
                  isOnBreak: _isOnBreak,
                  breakStartTime: _breakStartTime,
                ),

              SizedBox(height: 3.h),

              // Clock In/Out Button
              ClockButtonWidget(
                isClockedIn: _isClockedIn,
                isOnBreak: _isOnBreak,
                isLoading: _isLoading,
                onClockInOut: _handleClockInOut,
                onBreakToggle: _handleBreakToggle,
              ),

              if (_isClockedIn) ...[
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _handleBreakToggle,
                    icon: Icon(_isOnBreak ? Icons.play_arrow : Icons.pause),
                    label: Text(
                      _isOnBreak ? 'Reprendre le travail' : 'Commencer une pause',
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],

              SizedBox(height: 4.h),

              // Work Summary
              if (_isClockedIn && _clockInTime != null) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Résumé du jour',
                        style: AppTheme.lightTheme.textTheme.titleMedium,
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Heure d\'arrivée:'),
                          Text(
                            '${_clockInTime!.hour.toString().padLeft(2, '0')}:${_clockInTime!.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Temps travaillé:'),
                          Text(
                            _formatDuration(_currentTime.difference(_clockInTime!)),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
