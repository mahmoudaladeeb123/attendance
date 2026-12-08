/// نموذج يمثل المدرس في الجامعة.
class Instructor {
  final int? id;
  final int userId;
  final String employeeNumber;
  final String fullName;
  final String? email;
  final String? phone;
  final String department;
  final bool isActive;
  final String? createdAt;

  /// إنشاء كائن مدرس جديد.
  const Instructor({
    this.id,
    required this.userId,
    required this.employeeNumber,
    required this.fullName,
    this.email,
    this.phone,
    required this.department,
    this.isActive = true,
    this.createdAt,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن Instructor.
  factory Instructor.fromMap(Map<String, dynamic> map) {
    return Instructor(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      employeeNumber: map['employee_number'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      department: map['department'] as String,
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'] as String?,
    );
  }

  /// تحويل كائن المدرس إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'employee_number': employeeNumber,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'department': department,
      'is_active': isActive ? 1 : 0,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// إنشاء نسخة جديدة من المدرس مع تعديل بعض البيانات.
  Instructor copyWith({
    int? id,
    int? userId,
    String? employeeNumber,
    String? fullName,
    String? email,
    bool clearEmail = false,
    String? phone,
    bool clearPhone = false,
    String? department,
    bool? isActive,
    String? createdAt,
  }) {
    return Instructor(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      employeeNumber: employeeNumber ?? this.employeeNumber,
      fullName: fullName ?? this.fullName,
      email: clearEmail ? null : email ?? this.email,
      phone: clearPhone ? null : phone ?? this.phone,
      department: department ?? this.department,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// إرجاع حالة المدرس باللغة العربية.
  String get statusLabel => isActive ? 'فعال' : 'غير فعال';

  /// إرجاع المعلومات الأساسية للمدرس.
  @override
  String toString() {
    return 'Instructor('
        'id: $id, '
        'userId: $userId, '
        'employeeNumber: $employeeNumber, '
        'fullName: $fullName, '
        'department: $department, '
        'isActive: $isActive'
        ')';
  }
}
