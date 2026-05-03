class TimeEntryModel {
  final String id;
  final String employeeId;
  final DateTime clockIn;
  final DateTime? clockOut;
  final DateTime? breakStart;
  final DateTime? breakEnd;
  final double? totalHours;
  final int breakDuration; // En minutes
  final String status; // clocked_in, on_break, clocked_out
  final double? locationLat;
  final double? locationLng;
  final String? locationAddress;
  final String? clockInPhotoUrl;
  final String? clockOutPhotoUrl;
  final String? notes;
  final bool isManual;
  final String? approvedBy;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Champs additionnels pour l'affichage (non stockés en DB)
  final String? employeeFirstName;
  final String? employeeLastName;
  final String? employeePhotoUrl;
  final String? employeePosition;

  TimeEntryModel({
    required this.id,
    required this.employeeId,
    required this.clockIn,
    this.clockOut,
    this.breakStart,
    this.breakEnd,
    this.totalHours,
    this.breakDuration = 0,
    required this.status,
    this.locationLat,
    this.locationLng,
    this.locationAddress,
    this.clockInPhotoUrl,
    this.clockOutPhotoUrl,
    this.notes,
    this.isManual = false,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
    required this.updatedAt,
    this.employeeFirstName,
    this.employeeLastName,
    this.employeePhotoUrl,
    this.employeePosition,
  });

  String get employeeFullName =>
      '${employeeFirstName ?? ''} ${employeeLastName ?? ''}'.trim();

  Duration get workDuration {
    if (clockOut != null) {
      return clockOut!.difference(clockIn) -
          Duration(minutes: breakDuration);
    }
    return DateTime.now().difference(clockIn) -
        Duration(minutes: breakDuration);
  }

  factory TimeEntryModel.fromJson(Map<String, dynamic> json) {
    return TimeEntryModel(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      clockIn: DateTime.parse(json['clock_in'] as String),
      clockOut: json['clock_out'] != null
          ? DateTime.parse(json['clock_out'] as String)
          : null,
      breakStart: json['break_start'] != null
          ? DateTime.parse(json['break_start'] as String)
          : null,
      breakEnd: json['break_end'] != null
          ? DateTime.parse(json['break_end'] as String)
          : null,
      totalHours: json['total_hours'] != null
          ? double.parse(json['total_hours'].toString())
          : null,
      breakDuration: json['break_duration'] as int? ?? 0,
      status: json['status'] as String,
      locationLat: json['location_lat'] != null
          ? double.parse(json['location_lat'].toString())
          : null,
      locationLng: json['location_lng'] != null
          ? double.parse(json['location_lng'].toString())
          : null,
      locationAddress: json['location_address'] as String?,
      clockInPhotoUrl: json['clock_in_photo_url'] as String?,
      clockOutPhotoUrl: json['clock_out_photo_url'] as String?,
      notes: json['notes'] as String?,
      isManual: json['is_manual'] as bool? ?? false,
      approvedBy: json['approved_by'] as String?,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      employeeFirstName: json['first_name'] as String?,
      employeeLastName: json['last_name'] as String?,
      employeePhotoUrl: json['photo_url'] as String?,
      employeePosition: json['position'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'clock_in': clockIn.toIso8601String(),
      'clock_out': clockOut?.toIso8601String(),
      'break_start': breakStart?.toIso8601String(),
      'break_end': breakEnd?.toIso8601String(),
      'total_hours': totalHours,
      'break_duration': breakDuration,
      'status': status,
      'location_lat': locationLat,
      'location_lng': locationLng,
      'location_address': locationAddress,
      'clock_in_photo_url': clockInPhotoUrl,
      'clock_out_photo_url': clockOutPhotoUrl,
      'notes': notes,
      'is_manual': isManual,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  TimeEntryModel copyWith({
    String? id,
    String? employeeId,
    DateTime? clockIn,
    DateTime? clockOut,
    DateTime? breakStart,
    DateTime? breakEnd,
    double? totalHours,
    int? breakDuration,
    String? status,
    double? locationLat,
    double? locationLng,
    String? locationAddress,
    String? clockInPhotoUrl,
    String? clockOutPhotoUrl,
    String? notes,
    bool? isManual,
    String? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TimeEntryModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      clockIn: clockIn ?? this.clockIn,
      clockOut: clockOut ?? this.clockOut,
      breakStart: breakStart ?? this.breakStart,
      breakEnd: breakEnd ?? this.breakEnd,
      totalHours: totalHours ?? this.totalHours,
      breakDuration: breakDuration ?? this.breakDuration,
      status: status ?? this.status,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      locationAddress: locationAddress ?? this.locationAddress,
      clockInPhotoUrl: clockInPhotoUrl ?? this.clockInPhotoUrl,
      clockOutPhotoUrl: clockOutPhotoUrl ?? this.clockOutPhotoUrl,
      notes: notes ?? this.notes,
      isManual: isManual ?? this.isManual,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
