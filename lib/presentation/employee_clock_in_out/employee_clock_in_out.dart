import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/clock_button_widget.dart';
import './widgets/clock_status_widget.dart';
import './widgets/location_widget.dart';
import './widgets/manual_time_entry_widget.dart';
import './widgets/photo_verification_widget.dart';

class EmployeeClockInOut extends StatefulWidget {
  const EmployeeClockInOut({Key? key}) : super(key: key);

  @override
  State<EmployeeClockInOut> createState() => _EmployeeClockInOutState();
}

class _EmployeeClockInOutState extends State<EmployeeClockInOut> {
  // Mock employee data
  final Map<String, dynamic> currentEmployee = {
    "id": 1,
    "name": "Marie Dubois",
    "position": "Serveuse",
    "avatar":
        "https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=400",
    "isManager": false,
  };

  // Mock restaurant location
  final Map<String, dynamic> restaurantLocation = {
    "name": "POKAWA - République",
    "address": "15 Boulevard Saint-Martin, 75003 Paris",
    "latitude": 48.8676,
    "longitude": 2.3608,
    "radius": 100, // meters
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
  bool _isPhotoRequired = true;

  // Current time
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _initializeScreen();
    _startTimeUpdater();
  }

  void _initializeScreen() {
    // Simulate loading location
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
    // Update current time every second
    Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now())
        .listen((time) {
      if (mounted) {
        setState(() {
          _currentTime = time;
        });
      }
    });
  }

  void _handleClockInOut() {
    if (_isLoading) return;

    // Validation checks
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

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          if (_isClockedIn) {
            // Clock out
            _isClockedIn = false;
            _isOnBreak = false;
            _clockInTime = null;
            _breakStartTime = null;
            _capturedPhoto = null;
            _showSuccessMessage('Pointage de sortie enregistré avec succès');
          } else {
            // Clock in
            _isClockedIn = true;
            _clockInTime = DateTime.now();
            _showSuccessMessage('Pointage d\'entrée enregistré avec succès');
          }
          _isLoading = false;
        });

        // Auto return to dashboard after success
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/dashboard-overview');
          }
        });
      }
    });
  }

  void _handleBreakToggle() {
    if (_isLoading || !_isClockedIn) return;

    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          if (_isOnBreak) {
            // End break
            _isOnBreak = false;
            _breakStartTime = null;
            _showSuccessMessage('Reprise du travail enregistrée');
          } else {
            // Start break
            _isOnBreak = true;
            _breakStartTime = DateTime.now();
            _showSuccessMessage('Début de pause enregistré');
          }
          _isLoading = false;
        });
      }
    });
  }

  void _handlePhotoTaken(XFile? photo) {
    setState(() {
      _capturedPhoto = photo;
    });
  }

  void _handleManualTimeEntry(DateTime dateTime, String reason) {
    _showSuccessMessage('Saisie manuelle enregistrée: $reason');
  }

  void _showSuccessMessage(String message) {
    HapticFeedback.lightImpact();
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.getSuccessColor(true),
      textColor: Colors.white,
      fontSize: 14.sp,
    );
  }

  void _showErrorMessage(String message) {
    HapticFeedback.heavyImpact();
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.error,
      textColor: Colors.white,
      fontSize: 14.sp,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Pointage'),
        leading: IconButton(
          onPressed: () =>
              Navigator.pushReplacementNamed(context, '/dashboard-overview'),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
            size: 6.w,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/individual-employee-profile'),
            icon: Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: CustomImageWidget(
                  imageUrl: currentEmployee["avatar"],
                  width: 8.w,
                  height: 8.w,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SizedBox(width: 4.w),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Employee info header
              Container(
                width: 90.w,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(3.w),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.lightTheme.colorScheme.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 15.w,
                      height: 15.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: CustomImageWidget(
                          imageUrl: currentEmployee["avatar"],
                          width: 15.w,
                          height: 15.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentEmployee["name"],
                            style: AppTheme.lightTheme.textTheme.titleLarge
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            currentEmployee["position"],
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 1.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 2.w, vertical: 0.5.h),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(1.w),
                            ),
                            child: Text(
                              '${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}:${_currentTime.second.toString().padLeft(2, '0')}',
                              style: AppTheme.getMonospaceTextStyle(
                                isLight: true,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                              ).copyWith(
                                color: AppTheme.lightTheme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 4.h),

              // Clock status
              ClockStatusWidget(
                isClockedIn: _isClockedIn,
                clockInTime: _clockInTime,
                breakStartTime: _breakStartTime,
                isOnBreak: _isOnBreak,
              ),

              SizedBox(height: 4.h),

              // Main clock button
              ClockButtonWidget(
                isClockedIn: _isClockedIn,
                isOnBreak: _isOnBreak,
                onClockInOut: _handleClockInOut,
                onBreakToggle: _handleBreakToggle,
                isLoading: _isLoading,
              ),

              SizedBox(height: 4.h),

              // Location verification
              LocationWidget(
                locationName: _currentLocation,
                accuracy: _locationAccuracy,
                isLocationValid: _isLocationValid,
                isLoadingLocation: _isLoadingLocation,
              ),

              SizedBox(height: 4.h),

              // Photo verification
              PhotoVerificationWidget(
                onPhotoTaken: _handlePhotoTaken,
                isRequired: _isPhotoRequired,
                capturedPhoto: _capturedPhoto,
              ),

              SizedBox(height: 4.h),

              // Manual time entry (manager only)
              ManualTimeEntryWidget(
                onTimeSubmitted: _handleManualTimeEntry,
                isManager: currentEmployee["isManager"] ?? false,
              ),

              SizedBox(height: 6.h),

              // Quick navigation buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/time-reports'),
                      icon: CustomIconWidget(
                        iconName: 'schedule',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 4.w,
                      ),
                      label: Text('Mes horaires'),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/employee-management'),
                      icon: CustomIconWidget(
                        iconName: 'people',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 4.w,
                      ),
                      label: Text('Équipe'),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
