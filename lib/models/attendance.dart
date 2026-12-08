import '../utils/constants.dart';

/// نموذج يمثل سجل حضور الطالب في المحاضرة.
class Attendance {
  final int? id;
  final int lectureId;
  final int studentId;
  final String status;
  final int? recordedBy;
  final String? recordedAt;
  final String? notes;

  /// إنشاء سجل حضور جديد.
  const Attendance({
    this.id,
    required this.lectureId,
    required this.studentId,
    required this.status,
    this.recordedBy,
    this.recordedAt,
    this.notes,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن Attendance.
  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] as int?,
      lectureId: map['lecture_id'] as int,
      studentId: map['student_id'] as int,
      status: map['status'] as String,
      recordedBy: map['recorded_by'] as int?,
      recordedAt: map['recorded_at'] as String?,
      notes: map['notes'] as String?,
    );
  }

  /// تحويل كائن الحضور إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'lecture_id': lectureId,
      'student_id': studentId,
      'status': status,
      'recorded_by': recordedBy,
      if (recordedAt != null) 'recorded_at': recordedAt,
      'notes': notes,
    };
  }

  /// إنشاء نسخة جديدة من سجل الحضور مع تعديل البيانات.
  Attendance copyWith({
    int? id,
    int? lectureId,
    int? studentId,
    String? status,
    int? recordedBy,
    bool clearRecordedBy = false,
    String? recordedAt,
    String? notes,
    bool clearNotes = false,
  }) {
    return Attendance(
      id: id ?? this.id,
      lectureId: lectureId ?? this.lectureId,
      studentId: studentId ?? this.studentId,
      status: status ?? this.status,
      recordedBy: clearRecordedBy ? null : recordedBy ?? this.recordedBy,
      recordedAt: recordedAt ?? this.recordedAt,
      notes: clearNotes ? null : notes ?? this.notes,
    );
  }

  /// التحقق من أن الطالب حاضر.
  bool get isPresent => status == AttendanceStatus.present;

  /// التحقق من أن الطالب غائب.
  bool get isAbsent => status == AttendanceStatus.absent;

  /// التحقق من أن الطالب متأخر.
  bool get isLate => status == AttendanceStatus.late;

  /// التحقق من أن غياب الطالب بعذر.
  bool get isExcused => status == AttendanceStatus.excused;

  /// إرجاع حالة الحضور باللغة العربية.
  String get statusLabel => AttendanceStatus.label(status);

  /// التحقق من صحة حالة الحضور.
  bool get hasValidStatus => AttendanceStatus.values.contains(status);

  /// إرجاع المعلومات الأساسية لسجل الحضور.
  @override
  String toString() {
    return 'Attendance('
        'id: $id, '
        'lectureId: $lectureId, '
        'studentId: $studentId, '
        'status: $status, '
        'recordedBy: $recordedBy, '
        'recordedAt: $recordedAt'
        ')';
  }
}
