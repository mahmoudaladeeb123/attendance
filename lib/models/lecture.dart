import '../utils/constants.dart';

/// نموذج يمثل المحاضرة الدراسية في الجامعة.
class Lecture {
  final int? id;
  final int sectionId;
  final String lectureDate;
  final String startTime;
  final String endTime;
  final String? room;
  final String? topic;
  final String status;
  final String? notes;
  final String? createdAt;

  /// إنشاء كائن محاضرة جديدة.
  const Lecture({
    this.id,
    required this.sectionId,
    required this.lectureDate,
    required this.startTime,
    required this.endTime,
    this.room,
    this.topic,
    this.status = LectureStatus.scheduled,
    this.notes,
    this.createdAt,
  });

  /// تحويل صف من قاعدة البيانات إلى كائن Lecture.
  factory Lecture.fromMap(Map<String, dynamic> map) {
    return Lecture(
      id: map['id'] as int?,
      sectionId: map['section_id'] as int,
      lectureDate: map['lecture_date'] as String,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      room: map['room'] as String?,
      topic: map['topic'] as String?,
      status: map['status'] as String,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String?,
    );
  }

  /// تحويل كائن المحاضرة إلى بيانات قابلة للتخزين.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'section_id': sectionId,
      'lecture_date': lectureDate,
      'start_time': startTime,
      'end_time': endTime,
      'room': room,
      'topic': topic,
      'status': status,
      'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// إنشاء نسخة جديدة من المحاضرة مع تعديل بعض البيانات.
  Lecture copyWith({
    int? id,
    int? sectionId,
    String? lectureDate,
    String? startTime,
    String? endTime,
    String? room,
    bool clearRoom = false,
    String? topic,
    bool clearTopic = false,
    String? status,
    String? notes,
    bool clearNotes = false,
    String? createdAt,
  }) {
    return Lecture(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      lectureDate: lectureDate ?? this.lectureDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: clearRoom ? null : room ?? this.room,
      topic: clearTopic ? null : topic ?? this.topic,
      status: status ?? this.status,
      notes: clearNotes ? null : notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// التحقق من أن المحاضرة مجدولة.
  bool get isScheduled => status == LectureStatus.scheduled;

  /// التحقق من أن المحاضرة مكتملة.
  bool get isCompleted => status == LectureStatus.completed;

  /// التحقق من أن المحاضرة ملغاة.
  bool get isCancelled => status == LectureStatus.cancelled;

  /// إرجاع حالة المحاضرة باللغة العربية.
  String get statusLabel => LectureStatus.label(status);

  /// إرجاع وقت المحاضرة للعرض في الواجهات.
  String get timeRange => '$startTime - $endTime';

  /// تحويل الوقت إلى عدد الدقائق منذ منتصف الليل.
  static int _timeToMinutes(String time) {
    final pattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

    if (!pattern.hasMatch(time)) {
      throw FormatException('Invalid time format', time);
    }

    final parts = time.split(':');

    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// التحقق من صحة وقت بداية ونهاية المحاضرة.
  bool get hasValidTimeRange {
    try {
      return _timeToMinutes(endTime) > _timeToMinutes(startTime);
    } on FormatException {
      return false;
    }
  }

  /// حساب مدة المحاضرة بالدقائق.
  int get durationMinutes {
    if (!hasValidTimeRange) {
      throw StateError('Invalid lecture time range');
    }

    return _timeToMinutes(endTime) - _timeToMinutes(startTime);
  }

  /// إرجاع المعلومات الأساسية للمحاضرة.
  @override
  String toString() {
    return 'Lecture('
        'id: $id, '
        'sectionId: $sectionId, '
        'lectureDate: $lectureDate, '
        'startTime: $startTime, '
        'endTime: $endTime, '
        'room: $room, '
        'status: $status'
        ')';
  }
}
