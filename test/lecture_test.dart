import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/lecture.dart';
import 'package:attendance/utils/constants.dart';

void main() {
  const lecture = Lecture(
    id: 1,
    sectionId: 2,
    lectureDate: '2026-12-08',
    startTime: '09:00',
    endTime: '10:30',
    room: 'Lab 3',
    topic: 'Introduction to Flutter',
    status: LectureStatus.scheduled,
    notes: 'Test lecture',
    createdAt: '2026-12-08 08:00:00',
  );

  group('Lecture Model Tests', () {
    test('Lecture constructor works correctly', () {
      expect(lecture.id, 1);
      expect(lecture.sectionId, 2);
      expect(lecture.lectureDate, '2026-12-08');
      expect(lecture.startTime, '09:00');
      expect(lecture.endTime, '10:30');
      expect(lecture.room, 'Lab 3');
      expect(lecture.isScheduled, isTrue);
    });

    test('fromMap converts database row correctly', () {
      final result = Lecture.fromMap({
        'id': 2,
        'section_id': 3,
        'lecture_date': '2026-12-15',
        'start_time': '11:00',
        'end_time': '12:30',
        'room': 'Lab 4',
        'topic': 'Dart Programming',
        'status': 'completed',
        'notes': null,
        'created_at': '2026-12-08 10:00:00',
      });

      expect(result.id, 2);
      expect(result.sectionId, 3);
      expect(result.room, 'Lab 4');
      expect(result.isCompleted, isTrue);
      expect(result.notes, isNull);
    });

    test('toMap converts lecture correctly', () {
      final map = lecture.toMap();

      expect(map['id'], 1);
      expect(map['section_id'], 2);
      expect(map['lecture_date'], '2026-12-08');
      expect(map['start_time'], '09:00');
      expect(map['end_time'], '10:30');
      expect(map['room'], 'Lab 3');
      expect(map['topic'], 'Introduction to Flutter');
      expect(map['status'], LectureStatus.scheduled);
      expect(map['notes'], 'Test lecture');
      expect(map['created_at'], '2026-12-08 08:00:00');
    });

    test('Map round trip preserves lecture data', () {
      final restored = Lecture.fromMap(lecture.toMap());

      expect(restored.toMap(), equals(lecture.toMap()));
    });

    test('New lecture uses default scheduled status', () {
      const newLecture = Lecture(
        sectionId: 1,
        lectureDate: '2026-12-15',
        startTime: '10:00',
        endTime: '11:30',
      );

      final map = newLecture.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('created_at'), isFalse);
      expect(map['status'], LectureStatus.scheduled);
      expect(map['room'], isNull);
      expect(map['topic'], isNull);
      expect(map['notes'], isNull);
    });

    test('copyWith updates selected attributes', () {
      final updated = lecture.copyWith(room: 'Lab 5', topic: 'SQLite Database');

      expect(updated.room, 'Lab 5');
      expect(updated.topic, 'SQLite Database');
      expect(updated.sectionId, lecture.sectionId);

      expect(lecture.room, 'Lab 3');
      expect(lecture.topic, 'Introduction to Flutter');
    });

    test('copyWith can remove nullable attributes', () {
      final updated = lecture.copyWith(
        clearRoom: true,
        clearTopic: true,
        clearNotes: true,
      );

      expect(updated.room, isNull);
      expect(updated.topic, isNull);
      expect(updated.notes, isNull);

      expect(lecture.room, 'Lab 3');
      expect(lecture.notes, 'Test lecture');
    });

    test('Scheduled status works correctly', () {
      expect(lecture.isScheduled, isTrue);
      expect(lecture.isCompleted, isFalse);
      expect(lecture.isCancelled, isFalse);
    });

    test('Lecture can be completed', () {
      final completed = lecture.copyWith(status: LectureStatus.completed);

      expect(completed.isCompleted, isTrue);
      expect(completed.isScheduled, isFalse);
      expect(completed.statusLabel, 'مكتملة');
    });

    test('Lecture can be cancelled', () {
      final cancelled = lecture.copyWith(status: LectureStatus.cancelled);

      expect(cancelled.isCancelled, isTrue);
      expect(cancelled.isScheduled, isFalse);
      expect(cancelled.statusLabel, 'ملغاة');
    });

    test('Arabic status label is correct', () {
      expect(lecture.statusLabel, 'مجدولة');
    });

    test('Time range display is correct', () {
      expect(lecture.timeRange, '09:00 - 10:30');
    });

    test('Lecture duration is calculated correctly', () {
      expect(lecture.durationMinutes, 90);

      final longer = lecture.copyWith(endTime: '11:00');

      expect(longer.durationMinutes, 120);
    });

    test('Valid time range is accepted', () {
      expect(lecture.hasValidTimeRange, isTrue);
    });

    test('End time before start time is rejected', () {
      final invalid = lecture.copyWith(endTime: '08:00');

      expect(invalid.hasValidTimeRange, isFalse);

      expect(() => invalid.durationMinutes, throwsStateError);
    });

    test('Equal start and end times are rejected', () {
      final invalid = lecture.copyWith(endTime: '09:00');

      expect(invalid.hasValidTimeRange, isFalse);
    });

    test('Invalid time format is rejected', () {
      final invalidHour = lecture.copyWith(startTime: '25:00');

      final invalidMinute = lecture.copyWith(endTime: '10:75');

      final invalidFormat = lecture.copyWith(startTime: '9:00');

      expect(invalidHour.hasValidTimeRange, isFalse);
      expect(invalidMinute.hasValidTimeRange, isFalse);
      expect(invalidFormat.hasValidTimeRange, isFalse);
    });

    test('fromMap handles nullable fields', () {
      final result = Lecture.fromMap({
        'id': 3,
        'section_id': 1,
        'lecture_date': '2026-12-15',
        'start_time': '09:00',
        'end_time': '10:00',
        'room': null,
        'topic': null,
        'status': 'scheduled',
        'notes': null,
        'created_at': null,
      });

      expect(result.room, isNull);
      expect(result.topic, isNull);
      expect(result.notes, isNull);
      expect(result.createdAt, isNull);
    });
  });
}
