/// نموذج يمثل الطالب المسجل في الجامعة.
class Student {
  final int? id;
  final String studentNumber;
  final String fullName;
  final String? email;
  final String? phone;
  final String department;
  final int academicYear;
  final bool isActive;
  final String? createdAt;

  /// إنشاء كائن طالب جديد.
  const Student({
    this.id,
    required this.studentNumber,
    required this.fullName,
    this.email,
    this.phone,
    required this.department,
    required this.academicYear,
    this.isActive = true,
    this.createdAt,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن Student.
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int?,
      studentNumber: map['student_number'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      department: map['department'] as String,
      academicYear: map['academic_year'] as int,
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'] as String?,
    );
  }

  /// تحويل كائن الطالب إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'student_number': studentNumber,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'department': department,
      'academic_year': academicYear,
      'is_active': isActive ? 1 : 0,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// إنشاء نسخة جديدة من الطالب مع تعديل بعض البيانات.
  Student copyWith({
    int? id,
    String? studentNumber,
    String? fullName,
    String? email,
    bool clearEmail = false,
    String? phone,
    bool clearPhone = false,
    String? department,
    int? academicYear,
    bool? isActive,
    String? createdAt,
  }) {
    return Student(
      id: id ?? this.id,
      studentNumber: studentNumber ?? this.studentNumber,
      fullName: fullName ?? this.fullName,
      email: clearEmail ? null : email ?? this.email,
      phone: clearPhone ? null : phone ?? this.phone,
      department: department ?? this.department,
      academicYear: academicYear ?? this.academicYear,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// إرجاع حالة الطالب باللغة العربية.
  String get statusLabel => isActive ? 'فعال' : 'غير فعال';

  /// إرجاع معلومات الطالب الأساسية.
  @override
  String toString() {
    return 'Student('
        'id: $id, '
        'studentNumber: $studentNumber, '
        'fullName: $fullName, '
        'department: $department, '
        'academicYear: $academicYear, '
        'isActive: $isActive'
        ')';
  }
}
