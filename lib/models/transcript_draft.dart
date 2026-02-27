import 'course_entry.dart';
import 'student_info.dart';

class TranscriptDraft {
  const TranscriptDraft({
    this.studentInfo = const StudentInfo(),
    this.courses = const [],
    this.lastUpdatedAtIso,
  });

  final StudentInfo studentInfo;
  final List<CourseEntry> courses;
  final String? lastUpdatedAtIso;

  TranscriptDraft copyWith({
    StudentInfo? studentInfo,
    List<CourseEntry>? courses,
    String? lastUpdatedAtIso,
    bool clearLastUpdatedAt = false,
  }) {
    return TranscriptDraft(
      studentInfo: studentInfo ?? this.studentInfo,
      courses: courses ?? this.courses,
      lastUpdatedAtIso: clearLastUpdatedAt
          ? null
          : (lastUpdatedAtIso ?? this.lastUpdatedAtIso),
    );
  }

  Map<String, dynamic> toJson() => {
        'studentInfo': studentInfo.toJson(),
        'courses': courses.map((e) => e.toJson()).toList(),
        'lastUpdatedAtIso': lastUpdatedAtIso,
      };

  factory TranscriptDraft.fromJson(Map<String, dynamic> json) {
    final rawStudent = json['studentInfo'];
    final rawCourses = json['courses'] as List<dynamic>? ?? const [];
    return TranscriptDraft(
      studentInfo: StudentInfo.fromJson(
        rawStudent == null ? {} : Map<String, dynamic>.from(rawStudent as Map),
      ),
      courses: rawCourses
          .map((e) => CourseEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      lastUpdatedAtIso: json['lastUpdatedAtIso'] as String?,
    );
  }
}

