import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_export.dart';
import '../../services/employee_service.dart';
import '../../models/employee_model.dart';
import './widgets/biometric_prompt_widget.dart';
import './widgets/pin_fallback_widget.dart';
import './widgets/pokawa_logo_widget.dart';
import './widgets/role_selection_widget.dart';

class BiometricLoginScreen extends StatefulWidget {
  const BiometricLoginScreen({Key? key}) : super(key: key);

  @override
  State<BiometricLoginScreen> createState() => _BiometricLoginScreenState();
}

class _BiometricLoginScreenState extends State<BiometricLoginScreen>
    with TickerProviderStateMixin {
  // Authentication states
  bool _isLoading = false;
  bool _showPinFallback = false;
  bool _showRoleSelection = false;
  bool _isPinLocked = false;

  // Error handling
  String? _biometricError;
  String? _pinError;
  int _failedAttempts = 0;
  int _lockoutSeconds = 0;

  // Services
  final EmployeeService _employeeService = EmployeeService();

  // Current employee
  EmployeeModel? _authenticatedEmployee;

  // Employee ID input
  final TextEditingController _employeeIdController = TextEditingController();

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _simulateInitialBiometricCheck();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  void _simulateInitialBiometricCheck() {
    // Simulate checking if biometric authentication is available
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        // In a real app, you would check if biometric authentication is available
        // For demo purposes, we'll assume it's available
      }
    });
  }

  Future<void> _handleBiometricAuthentication() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _biometricError = null;
    });

    try {
      // Simulate biometric authentication
      await Future.delayed(const Duration(seconds: 2));

      // Simulate random success/failure for demo
      final isSuccess = DateTime.now().millisecond % 3 != 0; // 66% success rate

      if (isSuccess) {
        _onBiometricSuccess();
      } else {
        _onBiometricFailure();
      }
    } catch (e) {
      _onBiometricFailure();
    }
  }

  void _onBiometricSuccess() {
    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = false;
      _biometricError = null;
      _showRoleSelection = true;
    });
  }

  void _onBiometricFailure() {
    HapticFeedback.mediumImpact();
    _failedAttempts++;

    setState(() {
      _isLoading = false;
      _biometricError = _failedAttempts >= 3
          ? 'Trop de tentatives échouées. Utilisez votre code PIN.'
          : 'Authentification échouée. Réessayez.';
    });

    if (_failedAttempts >= 3) {
      _startLockout();
    }
  }

  void _startLockout() {
    setState(() {
      _isPinLocked = true;
      _lockoutSeconds = 30;
    });

    _startLockoutTimer();
  }

  void _startLockoutTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _lockoutSeconds > 0) {
        setState(() {
          _lockoutSeconds--;
        });
        _startLockoutTimer();
      } else if (mounted) {
        setState(() {
          _isPinLocked = false;
          _lockoutSeconds = 0;
        });
      }
    });
  }

  void _showPinFallbackOption() {
    setState(() {
      _showPinFallback = true;
    });
  }

  Future<void> _handlePinEntry(String pin) async {
    if (_isPinLocked) return;

    final employeeId = _employeeIdController.text.trim();

    if (employeeId.isEmpty) {
      setState(() {
        _pinError = 'Veuillez entrer votre ID employé';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _pinError = null;
    });

    try {
      final employee = await _employeeService.authenticateWithPin(employeeId, pin);

      if (employee != null) {
        HapticFeedback.lightImpact();
        await _saveAuthenticatedEmployee(employee);
        _navigateToDashboard(employee);
      } else {
        HapticFeedback.mediumImpact();
        _failedAttempts++;

        setState(() {
          _isLoading = false;
          _pinError = _failedAttempts >= 3
              ? 'Trop de tentatives échouées.'
              : 'ID ou code PIN incorrect. Réessayez.';
        });

        if (_failedAttempts >= 3) {
          _startLockout();
        }

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _pinError = null;
            });
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _pinError = 'Erreur de connexion. Vérifiez votre connexion.';
      });
      print('Error authenticating: $e');
    }
  }

  Future<void> _saveAuthenticatedEmployee(EmployeeModel employee) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('employee_id', employee.id);
    await prefs.setString('employee_name', employee.fullName);
    await prefs.setString('employee_role', employee.role);
  }

  void _handleRoleSelection(String role) async {
    HapticFeedback.lightImpact();
    if (_authenticatedEmployee != null) {
      await _saveAuthenticatedEmployee(_authenticatedEmployee!);
      _navigateToDashboard(_authenticatedEmployee!);
    }
  }

  void _navigateToDashboard(EmployeeModel employee) {
    if (employee.role == 'employee') {
      Navigator.pushReplacementNamed(context, AppRoutes.employeeClockInOut);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboardOverview);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _employeeIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  children: [
                    SizedBox(height: 8.h),

                    // POKAWA Logo and Branding
                    const PokawaLogoWidget(),

                    SizedBox(height: 6.h),

                    // Biometric Authentication Section
                    if (!_showRoleSelection && !_showPinFallback)
                      BiometricPromptWidget(
                        onBiometricTap: _handleBiometricAuthentication,
                        isLoading: _isLoading,
                        errorMessage: _biometricError,
                      ),

                    // Role Selection Section
                    if (_showRoleSelection && !_showPinFallback)
                      RoleSelectionWidget(
                        onRoleSelected: _handleRoleSelection,
                        isVisible: _showRoleSelection,
                      ),

                    // PIN Fallback Section
                    if (_showPinFallback)
                      PinFallbackWidget(
                        onPinEntered: _handlePinEntry,
                        employeeIdController: _employeeIdController,
                        isVisible: _showPinFallback,
                        errorMessage: _pinError,
                        isLocked: _isPinLocked,
                        lockoutSeconds: _lockoutSeconds,
                      ),

                    SizedBox(height: 4.h),

                    // Alternative Authentication Options
                    if (!_showRoleSelection && !_showPinFallback) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Column(
                          children: [
                            // Use PIN Instead Button
                            TextButton(
                              onPressed: _showPinFallbackOption,
                              child: Text(
                                'Utiliser le code PIN',
                                style: AppTheme.lightTheme.textTheme.labelLarge
                                    ?.copyWith(
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),

                            SizedBox(height: 2.h),

                            // Help Text
                            Text(
                              'Authentifiez-vous pour accéder à l\'application de gestion du temps',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.7),
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Back to Biometric Button (when in PIN mode)
                    if (_showPinFallback && !_isPinLocked) ...[
                      SizedBox(height: 2.h),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _showPinFallback = false;
                            _pinError = null;
                            _failedAttempts = 0;
                          });
                        },
                        icon: CustomIconWidget(
                          iconName: 'fingerprint',
                          size: 4.w,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                        label: Text(
                          'Retour à l\'authentification biométrique',
                          style: AppTheme.lightTheme.textTheme.labelMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: 4.h),

                    // Footer Information
                    Container(
                      width: double.infinity,
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      child: Column(
                        children: [
                          Text(
                            'Version 1.0.0',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            '© 2024 POKAWA TimeTracker',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
