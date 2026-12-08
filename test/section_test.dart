import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/section.dart';

void main() {
  const section = Section(
    id: 1,
    subjectId: 2,
    instructorId: 5,
    sectionNumber: '1',
    semester: 'Fall',
    academicYear: '2026-2027',
    capacity: 30,
    isActive: true,
    createdAt: '2026-12-08 10:00:00',
  );

  group('Section Model Tests', () {
    test('Section constructor works correctly', () {
      expect(section.id, 1);
      expect(section.subjectId, 2);
      expect(section.instructorId, 5);
      expect(section.sectionNumber, '1');
      expect(section.semester, 'Fall');
      expect(section.academicYear, '2026-2027');
      expect(section.capacity, 30);
      expect(section.isActive, isTrue);
    });

    test('fromMap converts database row correctly', () {
      final result = Section.fromMap({
        'id': 2,
        'subject_id': 3,
        'instructor_id': 6,
        'section_number': '2',
        'semester': 'Spring',
        'academic_year': '2026-2027',
        'capacity': 25,
        'is_active': 1,
        'created_at': '2026-12-08 11:00:00',
      });

      expect(result.id, 2);
      expect(result.subjectId, 3);
      expect(result.instructorId, 6);
      expect(result.sectionNumber, '2');
      expect(result.semester, 'Spring');
      expect(result.capacity, 25);
      expect(result.isActive, isTrue);
    });

    test('toMap converts section correctly', () {
      final map = section.toMap();

      expect(map['id'], 1);
      expect(map['subject_id'], 2);
      expect(map['instructor_id'], 5);
      expect(map['section_number'], '1');
      expect(map['semester'], 'Fall');
      expect(map['academic_year'], '2026-2027');
      expect(map['capacity'], 30);
      expect(map['is_active'], 1);
      expect(map['created_at'], '2026-12-08 10:00:00');
    });

    test('Map round trip preserves section data', () {
      final restored = Section.fromMap(section.toMap());

      expect(restored.toMap(), equals(section.toMap()));
    });

    test('New section omits generated database fields', () {
      const newSection = Section(
        subjectId: 1,
        instructorId: 2,
        sectionNumber: '3',
        semester: 'Fall',
        academicYear: '2026-2027',
        capacity: 25,
      );

      final map = newSection.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('created_at'), isFalse);
      expect(map['is_active'], 1);
    });

    test('copyWith updates selected attributes', () {
      final updated = section.copyWith(capacity: 40, instructorId: 7);

      expect(updated.capacity, 40);
      expect(updated.instructorId, 7);
      expect(updated.subjectId, section.subjectId);

      expect(section.capacity, 30);
      expect(section.instructorId, 5);
    });

    test('Section can be deactivated', () {
      final inactive = section.copyWith(isActive: false);

      expect(inactive.isActive, isFalse);
      expect(inactive.toMap()['is_active'], 0);
      expect(section.isActive, isTrue);
    });

    test('Arabic status label is correct', () {
      expect(section.statusLabel, 'فعالة');

      final inactive = section.copyWith(isActive: false);

      expect(inactive.statusLabel, 'غير فعالة');
    });

    test('Display name is correct', () {
      expect(section.displayName, 'الشعبة 1');
    });

    test('Section with available seats allows enrollment', () {
      expect(section.hasAvailableSeats(22), isTrue);
    });

    test('Full section does not allow enrollment', () {
      expect(section.hasAvailableSeats(30), isFalse);
    });

    test('Inactive section does not allow enrollment', () {
      final inactive = section.copyWith(isActive: false);

      expect(inactive.hasAvailableSeats(10), isFalse);
    });

    test('Remaining seats are calculated correctly', () {
      expect(section.remainingSeats(22), 8);
      expect(section.remainingSeats(0), 30);
      expect(section.remainingSeats(30), 0);
    });

    test('Remaining seats cannot be negative', () {
      expect(section.remainingSeats(35), 0);
      expect(section.hasAvailableSeats(35), isFalse);
    });

    test('Negative enrollment count is rejected', () {
      expect(section.hasAvailableSeats(-1), isFalse);

      expect(() => section.remainingSeats(-1), throwsArgumentError);
    });
  });
}
