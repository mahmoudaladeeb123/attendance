import '../utils/constants.dart';

/// نموذج يمثل المستخدم في النظام.
class User {
  final int? id;
  final String username;
  final String passwordHash;
  final String fullName;
  final String? email;
  final String userType;
  final bool isActive;
  final String? createdAt;

  /// إنشاء كائن مستخدم جديد.
  const User({
    this.id,
    required this.username,
    required this.passwordHash,
    required this.fullName,
    this.email,
    required this.userType,
    this.isActive = true,
    this.createdAt,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن User.
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      username: map['username'] as String,
      passwordHash: map['password_hash'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String?,
      userType: map['user_type'] as String,
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'] as String?,
    );
  }

  /// تحويل كائن User إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'password_hash': passwordHash,
      'full_name': fullName,
      'email': email,
      'user_type': userType,
      'is_active': isActive ? 1 : 0,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// إنشاء نسخة جديدة من المستخدم مع تعديل بعض البيانات.
  User copyWith({
    int? id,
    String? username,
    String? passwordHash,
    String? fullName,
    String? email,
    bool clearEmail = false,
    String? userType,
    bool? isActive,
    String? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      fullName: fullName ?? this.fullName,
      email: clearEmail ? null : email ?? this.email,
      userType: userType ?? this.userType,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// التحقق من أن المستخدم مدير النظام.
  bool get isAdmin => userType == UserTypes.admin;

  /// التحقق من أن المستخدم موظف شؤون الطلاب.
  bool get isRegistrar => userType == UserTypes.registrar;

  /// التحقق من أن المستخدم مدرس.
  bool get isInstructor => userType == UserTypes.instructor;

  /// التحقق من أن المستخدم مشرف.
  bool get isSupervisor => userType == UserTypes.supervisor;

  /// إرجاع نوع المستخدم باللغة العربية.
  String get roleLabel => UserTypes.label(userType);

  /// التحقق من صلاحية المستخدم وحالة الحساب.
  bool hasPermission(Permission permission) {
    return isActive && RolePermissions.hasPermission(userType, permission);
  }

  /// إرجاع معلومات المستخدم دون كشف تجزئة كلمة المرور.
  @override
  String toString() {
    return 'User('
        'id: $id, '
        'username: $username, '
        'fullName: $fullName, '
        'userType: $userType, '
        'isActive: $isActive'
        ')';
  }
}
