/// نموذج يمثل الشعبة الدراسية في الجامعة.
class Section {
  final int? id;
  final int subjectId;
  final int instructorId;
  final String sectionNumber;
  final String semester;
  final String academicYear;
  final int capacity;
  final bool isActive;
  final String? createdAt;

  /// إنشاء كائن شعبة دراسية جديدة.
  const Section({
    this.id,
    required this.subjectId,
    required this.instructorId,
    required this.sectionNumber,
    required this.semester,
    required this.academicYear,
    required this.capacity,
    this.isActive = true,
    this.createdAt,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن Section.
  factory Section.fromMap(Map<String, dynamic> map) {
    return Section(
      id: map['id'] as int?,
      subjectId: map['subject_id'] as int,
      instructorId: map['instructor_id'] as int,
      sectionNumber: map['section_number'] as String,
      semester: map['semester'] as String,
      academicYear: map['academic_year'] as String,
      capacity: map['capacity'] as int,
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'] as String?,
    );
  }

  /// تحويل كائن الشعبة إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject_id': subjectId,
      'instructor_id': instructorId,
      'section_number': sectionNumber,
      'semester': semester,
      'academic_year': academicYear,
      'capacity': capacity,
      'is_active': isActive ? 1 : 0,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// إنشاء نسخة جديدة من الشعبة مع تعديل بعض البيانات.
  Section copyWith({
    int? id,
    int? subjectId,
    int? instructorId,
    String? sectionNumber,
    String? semester,
    String? academicYear,
    int? capacity,
    bool? isActive,
    String? createdAt,
  }) {
    return Section(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      instructorId: instructorId ?? this.instructorId,
      sectionNumber: sectionNumber ?? this.sectionNumber,
      semester: semester ?? this.semester,
      academicYear: academicYear ?? this.academicYear,
      capacity: capacity ?? this.capacity,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// إرجاع حالة الشعبة باللغة العربية.
  String get statusLabel => isActive ? 'فعالة' : 'غير فعالة';

  /// إرجاع اسم الشعبة للعرض في الواجهات.
  String get displayName => 'الشعبة $sectionNumber';

  /// التحقق من وجود أماكن متاحة في الشعبة.
  bool hasAvailableSeats(int enrolledStudents) {
    return isActive && enrolledStudents >= 0 && enrolledStudents < capacity;
  }

  /// حساب عدد المقاعد المتبقية في الشعبة.
  int remainingSeats(int enrolledStudents) {
    if (enrolledStudents < 0) {
      throw ArgumentError.value(
        enrolledStudents,
        'enrolledStudents',
        'Must not be negative',
      );
    }

    final remaining = capacity - enrolledStudents;

    return remaining > 0 ? remaining : 0;
  }

  /// إرجاع المعلومات الأساسية للشعبة الدراسية.
  @override
  String toString() {
    return 'Section('
        'id: $id, '
        'subjectId: $subjectId, '
        'instructorId: $instructorId, '
        'sectionNumber: $sectionNumber, '
        'semester: $semester, '
        'academicYear: $academicYear, '
        'capacity: $capacity, '
        'isActive: $isActive'
        ')';
  }
}
