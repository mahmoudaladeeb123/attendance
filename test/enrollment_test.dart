import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/enrollment.dart';
import 'package:attendance/utils/constants.dart';

void main() {
  const enrollment = Enrollment(
    id: 1,
    studentId: 5,
    sectionId: 12,
    enrollmentDate: '2026-12-08',
    status: EnrollmentStatus.active,
  );

  group('Enrollment Model Tests', () {
    test('Enrollment constructor works correctly', () {
      expect(enrollment.id, 1);
      expect(enrollment.studentId, 5);
      expect(enrollment.sectionId, 12);
      expect(enrollment.enrollmentDate, '2026-12-08');
      expect(enrollment.status, EnrollmentStatus.active);
    });

    test('fromMap converts database row correctly', () {
      final result = Enrollment.fromMap({
        'id': 2,
        'student_id': 6,
        'section_id': 13,
        'enrollment_date': '2026-12-09',
        'status': 'active',
      });

      expect(result.id, 2);
      expect(result.studentId, 6);
      expect(result.sectionId, 13);
      expect(result.enrollmentDate, '2026-12-09');
      expect(result.isActive, isTrue);
    });

    test('toMap converts enrollment correctly', () {
      final map = enrollment.toMap();

      expect(map['id'], 1);
      expect(map['student_id'], 5);
      expect(map['section_id'], 12);
      expect(map['enrollment_date'], '2026-12-08');
      expect(map['status'], EnrollmentStatus.active);
    });

    test('Map round trip preserves enrollment data', () {
      final restored = Enrollment.fromMap(enrollment.toMap());

      expect(restored.toMap(), equals(enrollment.toMap()));
    });

    test('New enrollment omits generated fields', () {
      const newEnrollment = Enrollment(studentId: 7, sectionId: 14);

      final map = newEnrollment.toMap();

      expect(map.containsKey('id'), isFalse);

      expect(map.containsKey('enrollment_date'), isFalse);

      expect(map['status'], EnrollmentStatus.active);
    });

    test('copyWith updates selected attributes', () {
      final updated = enrollment.copyWith(enrollmentDate: '2026-12-10');

      expect(updated.enrollmentDate, '2026-12-10');
      expect(updated.studentId, enrollment.studentId);
      expect(updated.sectionId, enrollment.sectionId);

      expect(enrollment.enrollmentDate, '2026-12-08');
    });

    test('Active enrollment status works correctly', () {
      expect(enrollment.isActive, isTrue);
      expect(enrollment.isWithdrawn, isFalse);
    });

    test('Student can withdraw from section', () {
      final withdrawn = enrollment.copyWith(status: EnrollmentStatus.withdrawn);

      expect(withdrawn.isWithdrawn, isTrue);
      expect(withdrawn.isActive, isFalse);

      expect(withdrawn.toMap()['status'], EnrollmentStatus.withdrawn);

      expect(enrollment.isActive, isTrue);
    });

    test('Withdrawn enrollment can be reactivated', () {
      final withdrawn = enrollment.copyWith(status: EnrollmentStatus.withdrawn);

      final reactivated = withdrawn.copyWith(status: EnrollmentStatus.active);

      expect(reactivated.isActive, isTrue);
      expect(reactivated.isWithdrawn, isFalse);
      expect(reactivated.id, enrollment.id);
    });

    test('Arabic status labels are correct', () {
      expect(enrollment.statusLabel, 'مسجل');

      final withdrawn = enrollment.copyWith(status: EnrollmentStatus.withdrawn);

      expect(withdrawn.statusLabel, 'منسحب');
    });

    test('Valid enrollment statuses are recognized', () {
      expect(enrollment.hasValidStatus, isTrue);

      final withdrawn = enrollment.copyWith(status: EnrollmentStatus.withdrawn);

      expect(withdrawn.hasValidStatus, isTrue);
    });

    test('Invalid enrollment status is detected', () {
      final invalid = enrollment.copyWith(status: 'invalid_status');

      expect(invalid.hasValidStatus, isFalse);
      expect(invalid.isActive, isFalse);
      expect(invalid.isWithdrawn, isFalse);
      expect(invalid.statusLabel, 'غير معروف');
    });

    test('fromMap handles missing generated fields', () {
      final result = Enrollment.fromMap({
        'student_id': 8,
        'section_id': 15,
        'status': EnrollmentStatus.active,
      });

      expect(result.id, isNull);
      expect(result.enrollmentDate, isNull);
      expect(result.isActive, isTrue);
    });

    test('toString contains essential information', () {
      final result = enrollment.toString();

      expect(result, contains('studentId: 5'));
      expect(result, contains('sectionId: 12'));
      expect(result, contains('status: active'));
    });
  });
}
