/// الإعدادات العامة للتطبيق.
class AppConfig {
  const AppConfig._();

  // Application information
  static const String appName =
      'نظام إدارة المحاضرات والحضور';

  static const String universityName =
      'الجامعة العربية الدولية';

  // Database configuration
  static const String databaseName =
      'aiu_attendance.db';

  static const int databaseVersion = 1;

  // Default administrator information
  static const String defaultAdminUsername =
      'admin1';

  static const String defaultAdminFullName =
      'مدير النظام';
}