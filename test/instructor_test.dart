import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/instructor.dart';

void main() {
  const instructor = Instructor(
    id: 1,
    userId: 5,
    employeeNumber: 'EMP001',
    fullName: 'أحمد محمد',
    email: 'teacher@example.com',
    phone: '0900000000',
    department: 'IT',
    isActive: true,
    createdAt: '2026-12-08 10:00:00',
  );

  group('Instructor Model Tests', () {
    test('Instructor constructor works correctly', () {
      expect(instructor.id, 1);
      expect(instructor.userId, 5);
      expect(instructor.employeeNumber, 'EMP001');
      expect(instructor.fullName, 'أحمد محمد');
      expect(instructor.department, 'IT');
      expect(instructor.isActive, isTrue);
    });

    test('fromMap converts database row correctly', () {
      final result = Instructor.fromMap({
        'id': 2,
        'user_id': 6,
        'employee_number': 'EMP002',
        'full_name': 'Test Instructor',
        'email': 'test@example.com',
        'phone': '0900000001',
        'department': 'IT',
        'is_active': 1,
        'created_at': '2026-12-08 11:00:00',
      });

      expect(result.id, 2);
      expect(result.userId, 6);
      expect(result.employeeNumber, 'EMP002');
      expect(result.fullName, 'Test Instructor');
      expect(result.isActive, isTrue);
    });

    test('toMap converts instructor correctly', () {
      final map = instructor.toMap();

      expect(map['id'], 1);
      expect(map['user_id'], 5);
      expect(map['employee_number'], 'EMP001');
      expect(map['full_name'], 'أحمد محمد');
      expect(map['email'], 'teacher@example.com');
      expect(map['phone'], '0900000000');
      expect(map['department'], 'IT');
      expect(map['is_active'], 1);
    });

    test('Map round trip preserves instructor data', () {
      final restored = Instructor.fromMap(instructor.toMap());

      expect(restored.toMap(), equals(instructor.toMap()));
    });

    test('New instructor omits generated fields', () {
      const newInstructor = Instructor(
        userId: 7,
        employeeNumber: 'EMP003',
        fullName: 'New Instructor',
        department: 'IT',
      );

      final map = newInstructor.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('created_at'), isFalse);
      expect(map['user_id'], 7);
      expect(map['is_active'], 1);
      expect(map['email'], isNull);
      expect(map['phone'], isNull);
    });

    test('copyWith updates selected attributes', () {
      final updated = instructor.copyWith(
        fullName: 'New Name',
        department: 'Software Engineering',
      );

      expect(updated.fullName, 'New Name');
      expect(updated.department, 'Software Engineering');
      expect(updated.userId, instructor.userId);

      expect(instructor.fullName, 'أحمد محمد');
      expect(instructor.department, 'IT');
    });

    test('copyWith preserves user relationship', () {
      final updated = instructor.copyWith(fullName: 'Updated Instructor');

      expect(updated.userId, 5);
      expect(updated.id, 1);
    });

    test('copyWith can remove an email address', () {
      final updated = instructor.copyWith(clearEmail: true);

      expect(updated.email, isNull);
      expect(instructor.email, 'teacher@example.com');
    });

    test('copyWith can remove a phone number', () {
      final updated = instructor.copyWith(clearPhone: true);

      expect(updated.phone, isNull);
      expect(instructor.phone, '0900000000');
    });

    test('Instructor can be deactivated', () {
      final inactive = instructor.copyWith(isActive: false);

      expect(inactive.isActive, isFalse);
      expect(inactive.toMap()['is_active'], 0);
      expect(instructor.isActive, isTrue);
    });

    test('Arabic status label is correct', () {
      expect(instructor.statusLabel, 'فعال');

      final inactive = instructor.copyWith(isActive: false);

      expect(inactive.statusLabel, 'غير فعال');
    });

    test('fromMap handles nullable fields', () {
      final result = Instructor.fromMap({
        'id': 3,
        'user_id': 8,
        'employee_number': 'EMP004',
        'full_name': 'Test Instructor',
        'email': null,
        'phone': null,
        'department': 'IT',
        'is_active': 0,
        'created_at': null,
      });

      expect(result.email, isNull);
      expect(result.phone, isNull);
      expect(result.createdAt, isNull);
      expect(result.isActive, isFalse);
    });
  });
}
