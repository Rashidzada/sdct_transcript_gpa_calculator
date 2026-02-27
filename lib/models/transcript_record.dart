import 'course_entry.dart';
import 'student_info.dart';

class TranscriptRecord {
  const TranscriptRecord({
    required this.id,
    required this.createdAtIso,
    required this.studentInfo,
    required this.courses,
    required this.gpa,
    required this.includedCreditHours,
    required this.totalGradePoints,
    required this.status,
    this.pdfPath,
  });

  final String id;
  final String createdAtIso;
  final StudentInfo studentInfo;
  final List<CourseEntry> courses;
  final double gpa;
  final int includedCreditHours;
  final double totalGradePoints;
  final String status;
  final String? pdfPath;

  TranscriptRecord copyWith({
    String? id,
    String? createdAtIso,
    StudentInfo? studentInfo,
    List<CourseEntry>? courses,
    double? gpa,
    int? includedCreditHours,
    double? totalGradePoints,
    String? status,
    String? pdfPath,
    bool clearPdfPath = false,
  }) {
    return TranscriptRecord(
      id: id ?? this.id,
      createdAtIso: createdAtIso ?? this.createdAtIso,
      studentInfo: studentInfo ?? this.studentInfo,
      courses: courses ?? this.courses,
      gpa: gpa ?? this.gpa,
      includedCreditHours: includedCreditHours ?? this.includedCreditHours,
      totalGradePoints: totalGradePoints ?? this.totalGradePoints,
      status: status ?? this.status,
      pdfPath: clearPdfPath ? null : (pdfPath ?? this.pdfPath),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAtIso': createdAtIso,
        'studentInfo': studentInfo.toJson(),
        'courses': courses.map((e) => e.toJson()).toList(),
        'gpa': gpa,
        'includedCreditHours': includedCreditHours,
        'totalGradePoints': totalGradePoints,
        'status': status,
        'pdfPath': pdfPath,
      };

  factory TranscriptRecord.fromJson(Map<String, dynamic> json) {
    return TranscriptRecord(
      id: json['id'] as String,
      createdAtIso: json['createdAtIso'] as String,
      studentInfo: StudentInfo.fromJson(
        Map<String, dynamic>.from((json['studentInfo'] as Map?) ?? {}),
      ),
      courses: ((json['courses'] as List<dynamic>?) ?? const [])
          .map((e) => CourseEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0,
      includedCreditHours: (json['includedCreditHours'] as num?)?.toInt() ?? 0,
      totalGradePoints: (json['totalGradePoints'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'Review',
      pdfPath: json['pdfPath'] as String?,
    );
  }
}

