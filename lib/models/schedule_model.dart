class ScheduleModel {
  final String id;
  final String employeeId;
  final DateTime scheduleDate;
  final DateTime shiftStart;
  final DateTime shiftEnd;
  final String? position;
  final String? notes;
  final bool isPublished;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Champs additionnels pour l'affichage
  final String? employeeFirstName;
  final String? employeeLastName;
  final String? employeePhotoUrl;

  ScheduleModel({
    required this.id,
    required this.employeeId,
    required this.scheduleDate,
    required this.shiftStart,
    required this.shiftEnd,
    this.position,
    this.notes,
    this.isPublished = false,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.employeeFirstName,
    this.employeeLastName,
    this.employeePhotoUrl,
  });

  String get employeeFullName =>
      '${employeeFirstName ?? ''} ${employeeLastName ?? ''}'.trim();

  Duration get shiftDuration => shiftEnd.difference(shiftStart);

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      scheduleDate: DateTime.parse(json['schedule_date'] as String),
      shiftStart: _parseTime(json['shift_start'] as String),
      shiftEnd: _parseTime(json['shift_end'] as String),
      position: json['position'] as String?,
      notes: json['notes'] as String?,
      isPublished: json['is_published'] as bool? ?? false,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      employeeFirstName: json['first_name'] as String?,
      employeeLastName: json['last_name'] as String?,
      employeePhotoUrl: json['photo_url'] as String?,
    );
  }

  static DateTime _parseTime(String timeString) {
    final parts = timeString.split(':');
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
      parts.length > 2 ? int.parse(parts[2].split('.')[0]) : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'schedule_date': scheduleDate.toIso8601String().split('T')[0],
      'shift_start':
          '${shiftStart.hour.toString().padLeft(2, '0')}:${shiftStart.minute.toString().padLeft(2, '0')}',
      'shift_end':
          '${shiftEnd.hour.toString().padLeft(2, '0')}:${shiftEnd.minute.toString().padLeft(2, '0')}',
      'position': position,
      'notes': notes,
      'is_published': isPublished,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ScheduleModel copyWith({
    String? id,
    String? employeeId,
    DateTime? scheduleDate,
    DateTime? shiftStart,
    DateTime? shiftEnd,
    String? position,
    String? notes,
    bool? isPublished,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      scheduleDate: scheduleDate ?? this.scheduleDate,
      shiftStart: shiftStart ?? this.shiftStart,
      shiftEnd: shiftEnd ?? this.shiftEnd,
      position: position ?? this.position,
      notes: notes ?? this.notes,
      isPublished: isPublished ?? this.isPublished,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
