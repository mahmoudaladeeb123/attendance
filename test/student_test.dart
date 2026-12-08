import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/student.dart';

void main() {
  const student = Student(
    id: 1,
    studentNumber: '20260001',
    fullName: 'أحمد محمد',
    email: 'student@example.com',
    phone: '0900000000',
    department: 'IT',
    academicYear: 3,
    isActive: true,
    createdAt: '2026-12-08 10:00:00',
  );

  group('Student Model Tests', () {
    test('Student constructor works correctly', () {
      expect(student.id, 1);
      expect(student.studentNumber, '20260001');
      expect(student.fullName, 'أحمد محمد');
      expect(student.department, 'IT');
      expect(student.academicYear, 3);
      expect(student.isActive, isTrue);
    });

    test('fromMap converts database row correctly', () {
      final result = Student.fromMap({
        'id': 2,
        'student_number': '20260002',
        'full_name': 'Test Student',
        'email': 'test@example.com',
        'phone': '0900000001',
        'department': 'IT',
        'academic_year': 2,
        'is_active': 1,
        'created_at': '2026-12-08 11:00:00',
      });

      expect(result.id, 2);
      expect(result.studentNumber, '20260002');
      expect(result.fullName, 'Test Student');
      expect(result.academicYear, 2);
      expect(result.isActive, isTrue);
    });

    test('toMap converts student correctly', () {
      final map = student.toMap();

      expect(map['id'], 1);
      expect(map['student_number'], '20260001');
      expect(map['full_name'], 'أحمد محمد');
      expect(map['email'], 'student@example.com');
      expect(map['phone'], '0900000000');
      expect(map['department'], 'IT');
      expect(map['academic_year'], 3);
      expect(map['is_active'], 1);
    });

    test('Map round trip preserves student data', () {
      final restored = Student.fromMap(student.toMap());

      expect(restored.toMap(), equals(student.toMap()));
    });

    test('New student omits generated database fields', () {
      const newStudent = Student(
        studentNumber: '20260003',
        fullName: 'New Student',
        department: 'IT',
        academicYear: 1,
      );

      final map = newStudent.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('created_at'), isFalse);
      expect(map['is_active'], 1);
      expect(map['email'], isNull);
      expect(map['phone'], isNull);
    });

    test('copyWith updates selected attributes', () {
      final updated = student.copyWith(fullName: 'New Name', academicYear: 4);

      expect(updated.fullName, 'New Name');
      expect(updated.academicYear, 4);
      expect(updated.studentNumber, student.studentNumber);

      expect(student.fullName, 'أحمد محمد');
      expect(student.academicYear, 3);
    });

    test('copyWith can remove an email address', () {
      final updated = student.copyWith(clearEmail: true);

      expect(updated.email, isNull);
      expect(student.email, 'student@example.com');
    });

    test('copyWith can remove a phone number', () {
      final updated = student.copyWith(clearPhone: true);

      expect(updated.phone, isNull);
      expect(student.phone, '0900000000');
    });

    test('Student can be deactivated', () {
      final inactive = student.copyWith(isActive: false);

      expect(inactive.isActive, isFalse);
      expect(inactive.toMap()['is_active'], 0);
      expect(student.isActive, isTrue);
    });

    test('Arabic status label is correct', () {
      expect(student.statusLabel, 'فعال');

      final inactive = student.copyWith(isActive: false);

      expect(inactive.statusLabel, 'غير فعال');
    });

    test('fromMap handles nullable fields', () {
      final result = Student.fromMap({
        'id': 3,
        'student_number': '20260003',
        'full_name': 'Test Student',
        'email': null,
        'phone': null,
        'department': 'IT',
        'academic_year': 1,
        'is_active': 0,
        'created_at': null,
      });

      expect(result.email, isNull);
      expect(result.phone, isNull);
      expect(result.createdAt, isNull);
      expect(result.isActive, isFalse);
    });

    test('Student number preserves leading zeros', () {
      final result = student.copyWith(studentNumber: '000123');

      final restored = Student.fromMap(result.toMap());

      expect(restored.studentNumber, '000123');
    });
  });
}
