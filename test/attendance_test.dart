import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/attendance.dart';
import 'package:attendance/utils/constants.dart';

void main() {
  const attendance = Attendance(
    id: 1,
    lectureId: 10,
    studentId: 5,
    status: AttendanceStatus.present,
    recordedBy: 2,
    recordedAt: '2026-12-08 09:00:00',
    notes: 'Test attendance',
  );

  group('Attendance Model Tests', () {
    test('Attendance constructor works correctly', () {
      expect(attendance.id, 1);
      expect(attendance.lectureId, 10);
      expect(attendance.studentId, 5);
      expect(attendance.status, AttendanceStatus.present);
      expect(attendance.recordedBy, 2);
    });

    test('fromMap converts database row correctly', () {
      final result = Attendance.fromMap({
        'id': 2,
        'lecture_id': 11,
        'student_id': 6,
        'status': 'absent',
        'recorded_by': 3,
        'recorded_at': '2026-12-08 10:00:00',
        'notes': null,
      });

      expect(result.id, 2);
      expect(result.lectureId, 11);
      expect(result.studentId, 6);
      expect(result.isAbsent, isTrue);
      expect(result.recordedBy, 3);
      expect(result.notes, isNull);
    });

    test('toMap converts attendance correctly', () {
      final map = attendance.toMap();

      expect(map['id'], 1);
      expect(map['lecture_id'], 10);
      expect(map['student_id'], 5);
      expect(map['status'], AttendanceStatus.present);
      expect(map['recorded_by'], 2);
      expect(map['recorded_at'], '2026-12-08 09:00:00');
      expect(map['notes'], 'Test attendance');
    });

    test('Map round trip preserves attendance data', () {
      final restored = Attendance.fromMap(attendance.toMap());

      expect(restored.toMap(), equals(attendance.toMap()));
    });

    test('New attendance omits generated fields', () {
      const newAttendance = Attendance(
        lectureId: 12,
        studentId: 7,
        status: AttendanceStatus.present,
      );

      final map = newAttendance.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('recorded_at'), isFalse);
      expect(map['recorded_by'], isNull);
      expect(map['notes'], isNull);
    });

    test('copyWith updates selected attributes', () {
      final updated = attendance.copyWith(
        status: AttendanceStatus.late,
        notes: 'Arrived late',
      );

      expect(updated.status, AttendanceStatus.late);
      expect(updated.notes, 'Arrived late');
      expect(updated.lectureId, attendance.lectureId);
      expect(updated.studentId, attendance.studentId);

      expect(attendance.isPresent, isTrue);
      expect(attendance.notes, 'Test attendance');
    });

    test('copyWith can remove recorder reference', () {
      final updated = attendance.copyWith(clearRecordedBy: true);

      expect(updated.recordedBy, isNull);
      expect(updated.toMap()['recorded_by'], isNull);
      expect(attendance.recordedBy, 2);
    });

    test('copyWith can remove attendance notes', () {
      final updated = attendance.copyWith(clearNotes: true);

      expect(updated.notes, isNull);
      expect(attendance.notes, 'Test attendance');
    });

    test('Present status works correctly', () {
      expect(attendance.isPresent, isTrue);
      expect(attendance.isAbsent, isFalse);
      expect(attendance.isLate, isFalse);
      expect(attendance.isExcused, isFalse);
    });

    test('Absent status works correctly', () {
      final absent = attendance.copyWith(status: AttendanceStatus.absent);

      expect(absent.isAbsent, isTrue);
      expect(absent.isPresent, isFalse);
    });

    test('Late status works correctly', () {
      final late = attendance.copyWith(status: AttendanceStatus.late);

      expect(late.isLate, isTrue);
      expect(late.isPresent, isFalse);
    });

    test('Excused status works correctly', () {
      final excused = attendance.copyWith(status: AttendanceStatus.excused);

      expect(excused.isExcused, isTrue);
      expect(excused.isAbsent, isFalse);
    });

    test('Arabic status labels are correct', () {
      expect(attendance.statusLabel, 'حاضر');

      expect(
        attendance.copyWith(status: AttendanceStatus.absent).statusLabel,
        'غائب',
      );

      expect(
        attendance.copyWith(status: AttendanceStatus.late).statusLabel,
        'متأخر',
      );

      expect(
        attendance.copyWith(status: AttendanceStatus.excused).statusLabel,
        'غياب بعذر',
      );
    });

    test('Valid attendance statuses are recognized', () {
      for (final status in AttendanceStatus.values) {
        final result = attendance.copyWith(status: status);

        expect(result.hasValidStatus, isTrue);
      }
    });

    test('Invalid attendance status is detected', () {
      final invalid = attendance.copyWith(status: 'invalid_status');

      expect(invalid.hasValidStatus, isFalse);
      expect(invalid.isPresent, isFalse);
      expect(invalid.isAbsent, isFalse);
      expect(invalid.isLate, isFalse);
      expect(invalid.isExcused, isFalse);
      expect(invalid.statusLabel, 'غير معروف');
    });

    test('fromMap handles nullable fields', () {
      final result = Attendance.fromMap({
        'id': 3,
        'lecture_id': 12,
        'student_id': 7,
        'status': AttendanceStatus.present,
        'recorded_by': null,
        'recorded_at': null,
        'notes': null,
      });

      expect(result.recordedBy, isNull);
      expect(result.recordedAt, isNull);
      expect(result.notes, isNull);
    });

    test('Attendance status can be corrected', () {
      final absent = attendance.copyWith(status: AttendanceStatus.absent);

      final corrected = absent.copyWith(
        status: AttendanceStatus.present,
        recordedBy: 4,
      );

      expect(corrected.isPresent, isTrue);
      expect(corrected.recordedBy, 4);
      expect(corrected.id, absent.id);
      expect(corrected.lectureId, absent.lectureId);
      expect(corrected.studentId, absent.studentId);
    });

    test('toString contains essential information', () {
      final result = attendance.toString();

      expect(result, contains('lectureId: 10'));
      expect(result, contains('studentId: 5'));
      expect(result, contains('status: present'));
      expect(result, contains('recordedBy: 2'));
    });
  });
}
