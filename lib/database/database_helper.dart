import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../config/app_config.dart';

/// نقطة الوصول الوحيدة إلى قاعدة بيانات SQLite المحلية.
class DatabaseHelper {
  DatabaseHelper._(this._pathOverride);

  /// النسخة الرئيسية المستخدمة في التطبيق.
  static final DatabaseHelper instance = DatabaseHelper._(null);

  /// إنشاء قاعدة بيانات بمسار مخصص للاختبارات.
  factory DatabaseHelper.forPath(String path) => DatabaseHelper._(path);

  final String? _pathOverride;

  Future<Database>? _opening;

  /// إعادة الاتصال نفسه عند طلب قاعدة البيانات.
  Future<Database> get database => _opening ??= _open();

  /// فتح قاعدة البيانات وإنشاؤها عند أول تشغيل.
  Future<Database> _open() async {
    try {
      final path =
          _pathOverride ??
          p.join(await getDatabasesPath(), AppConfig.databaseName);

      return await openDatabase(
        path,
        version: AppConfig.databaseVersion,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  /// تفعيل قيود المفاتيح الخارجية.
  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// إنشاء جميع الجداول والفهارس.
  static Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    for (final statement in createStatements) {
      batch.execute(statement);
    }

    await batch.commit(noResult: true);
  }

  /// إغلاق الاتصال بقاعدة البيانات.
  Future<void> close() async {
    final opening = _opening;

    if (opening == null) return;

    _opening = null;

    final db = await opening;
    await db.close();
  }

  /// جميع تعليمات إنشاء الجداول والفهارس.
  static const List<String> createStatements = [
    // ========================================
    // 1. جدول المستخدمين
    // ========================================

    '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL COLLATE NOCASE UNIQUE,
      password_hash TEXT NOT NULL,
      full_name TEXT NOT NULL,
      email TEXT COLLATE NOCASE UNIQUE,
      user_type TEXT NOT NULL
        CHECK (user_type IN (
          'admin',
          'registrar',
          'instructor',
          'supervisor'
        )),
      is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0, 1)),
      created_at TEXT NOT NULL
        DEFAULT CURRENT_TIMESTAMP
    )
    ''',

    // ========================================
    // 2. جدول الطلاب
    // ========================================
    '''
    CREATE TABLE students (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_number TEXT NOT NULL UNIQUE,
      full_name TEXT NOT NULL,
      email TEXT,
      phone TEXT,
      department TEXT NOT NULL,
      academic_year INTEGER NOT NULL
        CHECK (academic_year > 0),
      is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0, 1)),
      created_at TEXT NOT NULL
        DEFAULT CURRENT_TIMESTAMP
    )
    ''',

    // ========================================
    // 3. جدول المدرسين
    // ========================================
    '''
    CREATE TABLE instructors (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL UNIQUE,
      employee_number TEXT NOT NULL UNIQUE,
      full_name TEXT NOT NULL,
      email TEXT,
      phone TEXT,
      department TEXT NOT NULL,
      is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0, 1)),
      created_at TEXT NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

      FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT
    )
    ''',

    // ========================================
    // 4. جدول المواد
    // ========================================
    '''
    CREATE TABLE subjects (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      subject_code TEXT NOT NULL COLLATE NOCASE UNIQUE,
      subject_name TEXT NOT NULL,
      credit_hours INTEGER NOT NULL
        CHECK (credit_hours > 0),
      description TEXT,
      is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0, 1)),
      created_at TEXT NOT NULL
        DEFAULT CURRENT_TIMESTAMP
    )
    ''',

    // ========================================
    // 5. جدول الشعب
    // ========================================
    '''
    CREATE TABLE sections (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      subject_id INTEGER NOT NULL,
      instructor_id INTEGER NOT NULL,
      section_number TEXT NOT NULL,
      semester TEXT NOT NULL,
      academic_year TEXT NOT NULL,
      capacity INTEGER NOT NULL
        CHECK (capacity > 0),
      is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0, 1)),
      created_at TEXT NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

      UNIQUE (
        subject_id,
        section_number,
        semester,
        academic_year
      ),

      FOREIGN KEY (subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT,

      FOREIGN KEY (instructor_id)
        REFERENCES instructors(id)
        ON DELETE RESTRICT
    )
    ''',

    // ========================================
    // 6. جدول المحاضرات
    // ========================================
    '''
    CREATE TABLE lectures (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      section_id INTEGER NOT NULL,
      lecture_date TEXT NOT NULL,
      start_time TEXT NOT NULL,
      end_time TEXT NOT NULL,
      room TEXT,
      topic TEXT,
      status TEXT NOT NULL DEFAULT 'scheduled'
        CHECK (status IN (
          'scheduled',
          'completed',
          'cancelled'
        )),
      notes TEXT,
      created_at TEXT NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

      CHECK (end_time > start_time),

      UNIQUE (
        section_id,
        lecture_date,
        start_time
      ),

      FOREIGN KEY (section_id)
        REFERENCES sections(id)
        ON DELETE RESTRICT
    )
    ''',

    // ========================================
    // 7. جدول تسجيل الطلاب في الشعب
    // ========================================
    '''
    CREATE TABLE enrollments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_id INTEGER NOT NULL,
      section_id INTEGER NOT NULL,
      enrollment_date TEXT NOT NULL
        DEFAULT CURRENT_DATE,
      status TEXT NOT NULL DEFAULT 'active'
        CHECK (status IN (
          'active',
          'withdrawn'
        )),

      UNIQUE (student_id, section_id),

      FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

      FOREIGN KEY (section_id)
        REFERENCES sections(id)
        ON DELETE RESTRICT
    )
    ''',

    // ========================================
    // 8. جدول الحضور والغياب
    // ========================================
    '''
    CREATE TABLE attendance (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      lecture_id INTEGER NOT NULL,
      student_id INTEGER NOT NULL,
      status TEXT NOT NULL
        CHECK (status IN (
          'present',
          'absent',
          'late',
          'excused'
        )),
      recorded_by INTEGER,
      recorded_at TEXT NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
      notes TEXT,

      UNIQUE (lecture_id, student_id),

      FOREIGN KEY (lecture_id)
        REFERENCES lectures(id)
        ON DELETE RESTRICT,

      FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

      FOREIGN KEY (recorded_by)
        REFERENCES users(id)
        ON DELETE SET NULL
    )
    ''',

    // ========================================
    // Database indexes
    // ========================================
    '''
    CREATE INDEX idx_students_number
    ON students(student_number)
    ''',

    '''
    CREATE INDEX idx_subjects_code
    ON subjects(subject_code)
    ''',

    '''
    CREATE INDEX idx_sections_instructor
    ON sections(instructor_id)
    ''',

    '''
    CREATE INDEX idx_lectures_section
    ON lectures(section_id)
    ''',

    '''
    CREATE INDEX idx_enrollments_section
    ON enrollments(section_id)
    ''',

    '''
    CREATE INDEX idx_attendance_lecture
    ON attendance(lecture_id)
    ''',

    '''
    CREATE INDEX idx_attendance_status
    ON attendance(status)
    ''',
  ];
}
