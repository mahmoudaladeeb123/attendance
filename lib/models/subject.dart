/// نموذج يمثل المادة الدراسية في الجامعة.
class Subject {
  final int? id;
  final String subjectCode;
  final String subjectName;
  final int creditHours;
  final String? description;
  final bool isActive;
  final String? createdAt;

  /// إنشاء كائن مادة دراسية جديدة.
  const Subject({
    this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.creditHours,
    this.description,
    this.isActive = true,
    this.createdAt,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن Subject.
  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'] as int?,
      subjectCode: map['subject_code'] as String,
      subjectName: map['subject_name'] as String,
      creditHours: map['credit_hours'] as int,
      description: map['description'] as String?,
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'] as String?,
    );
  }

  /// تحويل كائن المادة إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject_code': subjectCode,
      'subject_name': subjectName,
      'credit_hours': creditHours,
      'description': description,
      'is_active': isActive ? 1 : 0,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// إنشاء نسخة جديدة من المادة مع تعديل بعض البيانات.
  Subject copyWith({
    int? id,
    String? subjectCode,
    String? subjectName,
    int? creditHours,
    String? description,
    bool clearDescription = false,
    bool? isActive,
    String? createdAt,
  }) {
    return Subject(
      id: id ?? this.id,
      subjectCode: subjectCode ?? this.subjectCode,
      subjectName: subjectName ?? this.subjectName,
      creditHours: creditHours ?? this.creditHours,
      description: clearDescription ? null : description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// إرجاع حالة المادة باللغة العربية.
  String get statusLabel => isActive ? 'فعالة' : 'غير فعالة';

  /// إرجاع رمز المادة واسمها للعرض في الواجهات.
  String get displayName => '$subjectCode - $subjectName';

  /// إرجاع المعلومات الأساسية للمادة الدراسية.
  @override
  String toString() {
    return 'Subject('
        'id: $id, '
        'subjectCode: $subjectCode, '
        'subjectName: $subjectName, '
        'creditHours: $creditHours, '
        'isActive: $isActive'
        ')';
  }
}
