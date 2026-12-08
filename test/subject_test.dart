import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/subject.dart';

void main() {
  const subject = Subject(
    id: 1,
    subjectCode: 'MAP101',
    subjectName: 'Mobile Applications',
    creditHours: 3,
    description: 'Flutter, Dart and SQLite',
    isActive: true,
    createdAt: '2026-12-08 10:00:00',
  );

  group('Subject Model Tests', () {
    test('Subject constructor works correctly', () {
      expect(subject.id, 1);
      expect(subject.subjectCode, 'MAP101');
      expect(subject.subjectName, 'Mobile Applications');
      expect(subject.creditHours, 3);
      expect(subject.isActive, isTrue);
    });

    test('fromMap converts database row correctly', () {
      final result = Subject.fromMap({
        'id': 2,
        'subject_code': 'CND201',
        'subject_name': 'Computer Network Design',
        'credit_hours': 3,
        'description': 'Network design principles',
        'is_active': 1,
        'created_at': '2026-12-08 11:00:00',
      });

      expect(result.id, 2);
      expect(result.subjectCode, 'CND201');
      expect(result.subjectName, 'Computer Network Design');
      expect(result.creditHours, 3);
      expect(result.isActive, isTrue);
    });

    test('toMap converts subject correctly', () {
      final map = subject.toMap();

      expect(map['id'], 1);
      expect(map['subject_code'], 'MAP101');
      expect(map['subject_name'], 'Mobile Applications');
      expect(map['credit_hours'], 3);
      expect(map['description'], 'Flutter, Dart and SQLite');
      expect(map['is_active'], 1);
      expect(map['created_at'], '2026-12-08 10:00:00');
    });

    test('Map round trip preserves subject data', () {
      final restored = Subject.fromMap(subject.toMap());

      expect(restored.toMap(), equals(subject.toMap()));
    });

    test('New subject omits generated database fields', () {
      const newSubject = Subject(
        subjectCode: 'AI301',
        subjectName: 'Artificial Intelligence',
        creditHours: 3,
      );

      final map = newSubject.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('created_at'), isFalse);
      expect(map['is_active'], 1);
      expect(map['description'], isNull);
    });

    test('copyWith updates selected attributes', () {
      final updated = subject.copyWith(
        subjectName: 'Advanced Mobile Applications',
        creditHours: 4,
      );

      expect(updated.subjectName, 'Advanced Mobile Applications');
      expect(updated.creditHours, 4);
      expect(updated.subjectCode, 'MAP101');

      expect(subject.subjectName, 'Mobile Applications');
      expect(subject.creditHours, 3);
    });

    test('copyWith can remove the description', () {
      final updated = subject.copyWith(clearDescription: true);

      expect(updated.description, isNull);
      expect(subject.description, 'Flutter, Dart and SQLite');
    });

    test('Subject can be deactivated', () {
      final inactive = subject.copyWith(isActive: false);

      expect(inactive.isActive, isFalse);
      expect(inactive.toMap()['is_active'], 0);
      expect(subject.isActive, isTrue);
    });

    test('Arabic status label is correct', () {
      expect(subject.statusLabel, 'فعالة');

      final inactive = subject.copyWith(isActive: false);

      expect(inactive.statusLabel, 'غير فعالة');
    });

    test('Display name combines code and name', () {
      expect(subject.displayName, 'MAP101 - Mobile Applications');
    });

    test('fromMap handles nullable fields', () {
      final result = Subject.fromMap({
        'id': 3,
        'subject_code': 'DB201',
        'subject_name': 'Database Systems',
        'credit_hours': 3,
        'description': null,
        'is_active': 0,
        'created_at': null,
      });

      expect(result.description, isNull);
      expect(result.createdAt, isNull);
      expect(result.isActive, isFalse);
    });

    test('toString contains essential information', () {
      final result = subject.toString();

      expect(result, contains('MAP101'));
      expect(result, contains('Mobile Applications'));
      expect(result, contains('creditHours: 3'));
    });
  });
}
