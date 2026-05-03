class EmployeeModel {
  final String id;
  final String employeeId;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phone;
  final String? photoUrl;
  final String role; // employee, manager, admin
  final String? position;
  final String? department;
  final double? hourlyRate;
  final String employmentStatus; // active, inactive, terminated
  final DateTime? hireDate;
  final DateTime? birthDate;
  final String? address;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? pinCode;
  final bool biometricEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  EmployeeModel({
    required this.id,
    required this.employeeId,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phone,
    this.photoUrl,
    required this.role,
    this.position,
    this.department,
    this.hourlyRate,
    this.employmentStatus = 'active',
    this.hireDate,
    this.birthDate,
    this.address,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.pinCode,
    this.biometricEnabled = false,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      photoUrl: json['photo_url'] as String?,
      role: json['role'] as String,
      position: json['position'] as String?,
      department: json['department'] as String?,
      hourlyRate: json['hourly_rate'] != null
          ? double.parse(json['hourly_rate'].toString())
          : null,
      employmentStatus: json['employment_status'] as String? ?? 'active',
      hireDate: json['hire_date'] != null
          ? DateTime.parse(json['hire_date'] as String)
          : null,
      birthDate: json['birth_date'] != null
          ? DateTime.parse(json['birth_date'] as String)
          : null,
      address: json['address'] as String?,
      emergencyContactName: json['emergency_contact_name'] as String?,
      emergencyContactPhone: json['emergency_contact_phone'] as String?,
      pinCode: json['pin_code'] as String?,
      biometricEnabled: json['biometric_enabled'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'photo_url': photoUrl,
      'role': role,
      'position': position,
      'department': department,
      'hourly_rate': hourlyRate,
      'employment_status': employmentStatus,
      'hire_date': hireDate?.toIso8601String(),
      'birth_date': birthDate?.toIso8601String(),
      'address': address,
      'emergency_contact_name': emergencyContactName,
      'emergency_contact_phone': emergencyContactPhone,
      'pin_code': pinCode,
      'biometric_enabled': biometricEnabled,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  EmployeeModel copyWith({
    String? id,
    String? employeeId,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? photoUrl,
    String? role,
    String? position,
    String? department,
    double? hourlyRate,
    String? employmentStatus,
    DateTime? hireDate,
    DateTime? birthDate,
    String? address,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? pinCode,
    bool? biometricEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      position: position ?? this.position,
      department: department ?? this.department,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      employmentStatus: employmentStatus ?? this.employmentStatus,
      hireDate: hireDate ?? this.hireDate,
      birthDate: birthDate ?? this.birthDate,
      address: address ?? this.address,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      pinCode: pinCode ?? this.pinCode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
