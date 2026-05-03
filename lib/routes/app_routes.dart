import 'package:flutter/material.dart';
import '../presentation/employee_clock_in_out/employee_clock_in_out_db.dart';
import '../presentation/dashboard_overview/dashboard_overview_db.dart';
import '../presentation/employee_management/employee_management_db.dart';
import '../presentation/individual_employee_profile/individual_employee_profile.dart';
import '../presentation/biometric_login_screen/biometric_login_screen.dart';
import '../presentation/time_reports/time_reports_db.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String employeeClockInOut = '/employee-clock-in-out';
  static const String dashboardOverview = '/dashboard-overview';
  static const String employeeManagement = '/employee-management';
  static const String individualEmployeeProfile =
      '/individual-employee-profile';
  static const String biometricLogin = '/biometric-login-screen';
  static const String timeReports = '/time-reports';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const BiometricLoginScreen(),
    employeeClockInOut: (context) => const EmployeeClockInOutDB(),
    dashboardOverview: (context) => const DashboardOverviewDB(),
    employeeManagement: (context) => const EmployeeManagementDB(),
    individualEmployeeProfile: (context) => const IndividualEmployeeProfile(),
    biometricLogin: (context) => const BiometricLoginScreen(),
    timeReports: (context) => const TimeReportsDB(),
    // Routes connectées à Supabase (DB)
  };
}
