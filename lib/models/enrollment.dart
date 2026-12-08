import '../utils/constants.dart';

/// نموذج يمثل تسجيل الطالب في الشعبة الدراسية.
class Enrollment {
  final int? id;
  final int studentId;
  final int sectionId;
  final String? enrollmentDate;
  final String status;

  /// إنشاء كائن تسجيل جديد.
  const Enrollment({
    this.id,
    required this.studentId,
    required this.sectionId,
    this.enrollmentDate,
    this.status = EnrollmentStatus.active,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن Enrollment.
  factory Enrollment.fromMap(Map<String, dynamic> map) {
    return Enrollment(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      sectionId: map['section_id'] as int,
      enrollmentDate: map['enrollment_date'] as String?,
      status: map['status'] as String,
    );
  }

  /// تحويل كائن التسجيل إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'student_id': studentId,
      'section_id': sectionId,
      if (enrollmentDate != null) 'enrollment_date': enrollmentDate,
      'status': status,
    };
  }

  /// إنشاء نسخة جديدة من التسجيل مع تعديل بعض البيانات.
  Enrollment copyWith({
    int? id,
    int? studentId,
    int? sectionId,
    String? enrollmentDate,
    String? status,
  }) {
    return Enrollment(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      sectionId: sectionId ?? this.sectionId,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      status: status ?? this.status,
    );
  }

  /// التحقق من أن تسجيل الطالب فعال.
  bool get isActive => status == EnrollmentStatus.active;

  /// التحقق من أن الطالب منسحب من الشعبة.
  bool get isWithdrawn => status == EnrollmentStatus.withdrawn;

  /// إرجاع حالة التسجيل باللغة العربية.
  String get statusLabel => EnrollmentStatus.label(status);

  /// التحقق من أن حالة التسجيل ضمن القيم المسموحة.
  bool get hasValidStatus => EnrollmentStatus.values.contains(status);

  /// إرجاع المعلومات الأساسية للتسجيل.
  @override
  String toString() {
    return 'Enrollment('
        'id: $id, '
        'studentId: $studentId, '
        'sectionId: $sectionId, '
        'enrollmentDate: $enrollmentDate, '
        'status: $status'
        ')';
  }
}
