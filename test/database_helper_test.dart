import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

import 'package:attendance/database/database_helper.dart';
import 'package:attendance/utils/constants.dart';

void main() {
  late DatabaseHelper helper;
  late Database db;

  setUpAll(() {
    ffi.sqfliteFfiInit();
    databaseFactory = ffi.databaseFactoryFfi;
  });

  setUp(() async {
    helper = DatabaseHelper.forPath(ffi.inMemoryDatabasePath);

    db = await helper.database;
  });

  tearDown(() async {
    await helper.close();
  });

  /// إنشاء مستخدم تجريبي.
  Future<int> insertUser({
    String username = 'testuser',
    String userType = UserTypes.admin,
    String? email,
  }) {
    return db.insert(DbTables.users, {
      'username': username,
      'password_hash': 'test_hash_only',
      'full_name': 'Test User',
      'user_type': userType,
      'email': email,
    });
  }

  /// إنشاء طالب تجريبي.
  Future<int> insertStudent() {
    return db.insert(DbTables.students, {
      'student_number': '20260001',
      'full_name': 'Test Student',
      'department': 'IT',
      'academic_year': 1,
    });
  }

  /// إنشاء شعبة مع المادة والمدرس.
  Future<int> insertSection() async {
    final userId = await insertUser(
      username: 'teacher1',
      userType: UserTypes.instructor,
    );

    final instructorId = await db.insert(DbTables.instructors, {
      'user_id': userId,
      'employee_number': 'EMP001',
      'full_name': 'Test Instructor',
      'department': 'IT',
    });

    final subjectId = await db.insert(DbTables.subjects, {
      'subject_code': 'MAP101',
      'subject_name': 'Mobile Application',
      'credit_hours': 3,
    });

    return db.insert(DbTables.sections, {
      'subject_id': subjectId,
      'instructor_id': instructorId,
      'section_number': '1',
      'semester': 'Fall',
      'academic_year': '2026-2027',
      'capacity': 30,
    });
  }

  /// إنشاء محاضرة تجريبية.
  Future<int> insertLecture(int sectionId) {
    return db.insert(DbTables.lectures, {
      'section_id': sectionId,
      'lecture_date': '2026-12-08',
      'start_time': '09:00',
      'end_time': '10:30',
    });
  }

  group('Database Helper Tests', () {
    test('All eight tables exist', () async {
      final rows = await db.rawQuery('''
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
        AND name NOT LIKE 'sqlite_%'
        AND name != 'android_metadata'
        ''');

      final tables = rows.map((row) => row['name'] as String).toSet();

      expect(
        tables,
        equals({
          DbTables.users,
          DbTables.students,
          DbTables.instructors,
          DbTables.subjects,
          DbTables.sections,
          DbTables.lectures,
          DbTables.enrollments,
          DbTables.attendance,
        }),
      );
    });

    test('Seven explicit indexes exist', () async {
      final rows = await db.rawQuery('''
        SELECT name
        FROM sqlite_master
        WHERE type = 'index'
        AND name LIKE 'idx_%'
        ''');

      expect(rows.length, 7);
    });

    test('Foreign keys are enabled', () async {
      final result = await db.rawQuery('PRAGMA foreign_keys');

      expect(result.first['foreign_keys'], 1);
    });

    test('Database connection is reused', () async {
      final first = await helper.database;
      final second = await helper.database;

      expect(identical(first, second), isTrue);
    });

    test('Valid user can be inserted', () async {
      final id = await insertUser();

      expect(id, greaterThan(0));
    });

    test('Duplicate username is rejected', () async {
      await insertUser(username: 'admin1');

      await expectLater(
        insertUser(username: 'ADMIN1'),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Duplicate email is rejected', () async {
      await insertUser(username: 'user1', email: 'test@example.com');

      await expectLater(
        insertUser(username: 'user2', email: 'TEST@example.com'),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Invalid user role is rejected', () async {
      await expectLater(
        insertUser(userType: 'invalid_role'),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Duplicate student number is rejected', () async {
      await insertStudent();

      await expectLater(insertStudent(), throwsA(isA<DatabaseException>()));
    });

    test('Invalid foreign key is rejected', () async {
      await expectLater(insertLecture(9999), throwsA(isA<DatabaseException>()));
    });

    test('Duplicate enrollment is rejected', () async {
      final studentId = await insertStudent();
      final sectionId = await insertSection();

      final enrollment = {'student_id': studentId, 'section_id': sectionId};

      await db.insert(DbTables.enrollments, enrollment);

      await expectLater(
        db.insert(DbTables.enrollments, enrollment),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Deleting enrolled student is restricted', () async {
      final studentId = await insertStudent();
      final sectionId = await insertSection();

      await db.insert(DbTables.enrollments, {
        'student_id': studentId,
        'section_id': sectionId,
      });

      await expectLater(
        db.delete(DbTables.students, where: 'id = ?', whereArgs: [studentId]),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Invalid attendance status is rejected', () async {
      final studentId = await insertStudent();
      final sectionId = await insertSection();
      final lectureId = await insertLecture(sectionId);

      await expectLater(
        db.insert(DbTables.attendance, {
          'student_id': studentId,
          'lecture_id': lectureId,
          'status': 'invalid_status',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Duplicate attendance is rejected', () async {
      final studentId = await insertStudent();
      final sectionId = await insertSection();
      final lectureId = await insertLecture(sectionId);

      final attendance = {
        'student_id': studentId,
        'lecture_id': lectureId,
        'status': AttendanceStatus.present,
      };

      await db.insert(DbTables.attendance, attendance);

      await expectLater(
        db.insert(DbTables.attendance, attendance),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Deleting recorder preserves attendance', () async {
      final userId = await insertUser();
      final studentId = await insertStudent();
      final sectionId = await insertSection();
      final lectureId = await insertLecture(sectionId);

      final attendanceId = await db.insert(DbTables.attendance, {
        'student_id': studentId,
        'lecture_id': lectureId,
        'status': AttendanceStatus.present,
        'recorded_by': userId,
      });

      await db.delete(DbTables.users, where: 'id = ?', whereArgs: [userId]);

      final rows = await db.query(
        DbTables.attendance,
        where: 'id = ?',
        whereArgs: [attendanceId],
      );

      expect(rows.length, 1);
      expect(rows.first['recorded_by'], isNull);
    });
  });
}
