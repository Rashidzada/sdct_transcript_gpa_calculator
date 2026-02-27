import '../models/course_entry.dart';
import '../models/grading_scale_row.dart';
import '../models/transcript_draft.dart';

class CourseEvaluation {
  const CourseEvaluation({
    required this.course,
    required this.includedInGpa,
    required this.letterGrade,
    required this.gradePoint,
    required this.gpxCh,
    this.exclusionReason,
  });

  final CourseEntry course;
  final bool includedInGpa;
  final String letterGrade;
  final double? gradePoint;
  final double? gpxCh;
  final String? exclusionReason;
}

class GpaComputation {
  const GpaComputation({
    required this.evaluations,
    required this.includedCreditHours,
    required this.totalGradePoints,
    required this.gpa,
    required this.status,
    required this.validationErrors,
  });

  final List<CourseEvaluation> evaluations;
  final int includedCreditHours;
  final double totalGradePoints;
  final double gpa;
  final String status;
  final List<String> validationErrors;

  bool get canGeneratePdf => validationErrors.isEmpty;
}

class GpaCalculatorService {
  GpaComputation evaluate(TranscriptDraft draft, List<GradingScaleRow> scale) {
    final errors = validateDraft(draft);
    final gpByScore = {for (final row in scale) row.score: row.gradePoint};

    var includedCh = 0;
    var totalGp = 0.0;
    final evaluations = <CourseEvaluation>[];

    for (final course in draft.courses) {
      final excludedReason = exclusionReason(course);
      final isIncluded = excludedReason == null;

      double? gp;
      double? gpxCh;
      String letter;

      if (course.gradeType == CourseGradeType.normal && course.marks != null) {
        final marks = course.marks!.clamp(0, 100);
        gp = gpByScore[marks] ?? 0.0;
        letter = letterGradeForMarks(marks);
        if (isIncluded) {
          gpxCh = gp * course.creditHours;
          includedCh += course.creditHours;
          totalGp += gpxCh;
        }
      } else if (course.gradeType == CourseGradeType.normal) {
        letter = '-';
      } else {
        letter = course.gradeType.label;
      }

      evaluations.add(
        CourseEvaluation(
          course: course,
          includedInGpa: isIncluded,
          letterGrade: letter,
          gradePoint: gp,
          gpxCh: gpxCh == null ? null : round2(gpxCh),
          exclusionReason: excludedReason,
        ),
      );
    }

    final gpa = includedCh == 0 ? 0.0 : round2(totalGp / includedCh);
    return GpaComputation(
      evaluations: evaluations,
      includedCreditHours: includedCh,
      totalGradePoints: round2(totalGp),
      gpa: gpa,
      status: gpa >= 2.0 ? 'Promoted' : 'Review',
      validationErrors: errors,
    );
  }

  List<String> validateDraft(TranscriptDraft draft) {
    final errors = <String>[];
    if (draft.courses.isEmpty) {
      errors.add('At least one course is required.');
    }
    for (var i = 0; i < draft.courses.length; i++) {
      final c = draft.courses[i];
      final rowNo = i + 1;
      if (c.title.trim().isEmpty) {
        errors.add('Course $rowNo title is required.');
      }
      if (c.gradeType == CourseGradeType.normal) {
        if (c.marks == null) {
          errors.add('Course $rowNo is missing marks.');
        } else if (c.marks! < 0 || c.marks! > 100) {
          errors.add('Course $rowNo marks must be between 0 and 100.');
        }
      }
      if (exclusionReason(c) == null && c.creditHours <= 0) {
        errors.add('Course $rowNo credit hours must be greater than 0.');
      }
    }
    return errors;
  }

  double gradePointFromMarks(int marks, List<GradingScaleRow> scale) {
    final score = marks.clamp(0, 100);
    for (final row in scale) {
      if (row.score == score) return row.gradePoint;
    }
    return 0.0;
  }

  String letterGradeForMarks(int marks) {
    if (marks >= 85) return 'A';
    if (marks >= 70) return 'B';
    if (marks >= 60) return 'C';
    if (marks >= 50) return 'D';
    return 'F';
  }

  String? exclusionReason(CourseEntry c) {
    if (c.gradeType == CourseGradeType.incomplete) return 'I (Incomplete)';
    if (c.gradeType == CourseGradeType.withdraw) return 'W (Withdraw)';
    if (c.gradeType == CourseGradeType.pass) return 'P (Pass)';
    if (c.ignoreInGpa) return 'NC / Ignore in GPA';
    return null;
  }

  double round2(double value) => (value * 100).roundToDouble() / 100;
}

