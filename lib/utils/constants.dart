/// أسماء جداول قاعدة البيانات.
class DbTables {
  const DbTables._();

  static const String users = 'users';
  static const String students = 'students';
  static const String instructors = 'instructors';
  static const String subjects = 'subjects';
  static const String sections = 'sections';
  static const String lectures = 'lectures';
  static const String enrollments = 'enrollments';
  static const String attendance = 'attendance';
}

/// أنواع المستخدمين في النظام.
class UserTypes {
  const UserTypes._();

  static const String admin = 'admin';
  static const String registrar = 'registrar';
  static const String instructor = 'instructor';
  static const String supervisor = 'supervisor';

  static const List<String> values = [
    admin,
    registrar,
    instructor,
    supervisor,
  ];

  /// إرجاع اسم نوع المستخدم باللغة العربية.
  static String label(String userType) {
    switch (userType) {
      case admin:
        return 'مدير النظام';
      case registrar:
        return 'موظف شؤون الطلاب';
      case instructor:
        return 'المدرس';
      case supervisor:
        return 'المشرف';
      default:
        return 'غير معروف';
    }
  }
}

/// حالات حضور الطلاب.
class AttendanceStatus {
  const AttendanceStatus._();

  static const String present = 'present';
  static const String absent = 'absent';
  static const String late = 'late';
  static const String excused = 'excused';

  static const List<String> values = [
    present,
    absent,
    late,
    excused,
  ];

  static String label(String status) {
    switch (status) {
      case present:
        return 'حاضر';
      case absent:
        return 'غائب';
      case late:
        return 'متأخر';
      case excused:
        return 'غياب بعذر';
      default:
        return 'غير معروف';
    }
  }
}

/// حالات المحاضرات.
class LectureStatus {
  const LectureStatus._();

  static const String scheduled = 'scheduled';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';

  static const List<String> values = [
    scheduled,
    completed,
    cancelled,
  ];

  static String label(String status) {
    switch (status) {
      case scheduled:
        return 'مجدولة';
      case completed:
        return 'مكتملة';
      case cancelled:
        return 'ملغاة';
      default:
        return 'غير معروف';
    }
  }
}

/// حالات تسجيل الطلاب في الشعب.
class EnrollmentStatus {
  const EnrollmentStatus._();

  static const String active = 'active';
  static const String withdrawn = 'withdrawn';

  static const List<String> values = [
    active,
    withdrawn,
  ];

  static String label(String status) {
    switch (status) {
      case active:
        return 'مسجل';
      case withdrawn:
        return 'منسحب';
      default:
        return 'غير معروف';
    }
  }
}

/// جميع الصلاحيات الموجودة في النظام.
enum Permission {
  manageUsers,
  manageStudents,
  manageInstructors,
  manageSubjects,
  manageSections,
  viewEnrollments,
  manageLectures,
  recordAttendance,
  editAttendance,
  viewAttendance,
  viewReports,
}

/// تحديد الصلاحيات الخاصة بكل نوع مستخدم.
class RolePermissions {
  const RolePermissions._();

  static const Map<String, Set<Permission>> permissions = {
    // مدير النظام
    UserTypes.admin: {
      Permission.manageUsers,
      Permission.manageStudents,
      Permission.manageInstructors,
      Permission.manageSubjects,
      Permission.manageSections,
      Permission.viewEnrollments,
      Permission.manageLectures,
      Permission.recordAttendance,
      Permission.editAttendance,
      Permission.viewAttendance,
      Permission.viewReports,
    },

    // موظف شؤون الطلاب
    UserTypes.registrar: {
      Permission.manageStudents,
      Permission.manageInstructors,
      Permission.manageSubjects,
      Permission.manageSections,
      Permission.viewEnrollments,
      Permission.manageLectures,
      Permission.viewAttendance,
    },

    // المدرس
    UserTypes.instructor: {
      Permission.viewEnrollments,
      Permission.recordAttendance,
      Permission.editAttendance,
      Permission.viewAttendance,
      Permission.viewReports,
    },

    // المشرف
    UserTypes.supervisor: {
      Permission.viewEnrollments,
      Permission.viewAttendance,
      Permission.viewReports,
    },
  };

  /// التحقق من امتلاك المستخدم لصلاحية معينة.
  static bool hasPermission(
      String userType,
      Permission permission,
      ) {
    return permissions[userType]?.contains(permission) ??
        false;
  }

  /// إرجاع جميع الصلاحيات الخاصة بالمستخدم.
  static Set<Permission> getPermissions(String userType) {
    return permissions[userType] ?? const <Permission>{};
  }
}