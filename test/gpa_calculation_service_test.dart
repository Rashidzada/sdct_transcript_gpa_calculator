import 'package:flutter_test/flutter_test.dart';
import 'package:sdct_transcript_gpa_calculator/core/constants/default_grading_scale.dart';
import 'package:sdct_transcript_gpa_calculator/models/course_entry.dart';
import 'package:sdct_transcript_gpa_calculator/models/student_info.dart';
import 'package:sdct_transcript_gpa_calculator/models/transcript_draft.dart';
import 'package:sdct_transcript_gpa_calculator/services/gpa_calculator_service.dart';

void main() {
  final service = GpaCalculatorService();
  final scale = DefaultGradingScale.rows();

  group('GPA calculation correctness', () {
    test('calculates GPA using exact SDCT table and CH weighting', () {
      final draft = TranscriptDraft(
        studentInfo: const StudentInfo(name: 'Test Student'),
        courses: const [
          CourseEntry(
            id: '1',
            title: 'Course A',
            creditHours: 3,
            marks: 84, // 3.9
          ),
          CourseEntry(
            id: '2',
            title: 'Course B',
            creditHours: 4,
            marks: 72, // 3.0
          ),
          CourseEntry(
            id: '3',
            title: 'Course C',
            creditHours: 2,
            marks: 50, // 1.0
          ),
        ],
      );

      final result = service.evaluate(draft, scale);

      // ((3.9*3) + (3.0*4) + (1.0*2)) / 9 = 25.7 / 9 = 2.855... => 2.86
      expect(result.includedCreditHours, 9);
      expect(result.totalGradePoints, 25.7);
      expect(result.gpa, 2.86);
      expect(result.status, 'Promoted');
    });

    test('excludes I/W/P and NC from GPA numerator/denominator', () {
      final draft = TranscriptDraft(
        studentInfo: const StudentInfo(name: 'Test Student'),
        courses: const [
          CourseEntry(id: '1', title: 'Included', creditHours: 3, marks: 80), // 3.5
          CourseEntry(
            id: '2',
            title: 'Incomplete',
            creditHours: 3,
            marks: 90,
            gradeType: CourseGradeType.incomplete,
          ),
          CourseEntry(
            id: '3',
            title: 'Withdraw',
            creditHours: 3,
            marks: 90,
            gradeType: CourseGradeType.withdraw,
          ),
          CourseEntry(
            id: '4',
            title: 'Pass',
            creditHours: 3,
            gradeType: CourseGradeType.pass,
          ),
          CourseEntry(
            id: '5',
            title: 'NC',
            creditHours: 4,
            marks: 84,
            ignoreInGpa: true,
          ),
        ],
      );

      final result = service.evaluate(draft, scale);

      expect(result.includedCreditHours, 3);
      expect(result.totalGradePoints, 10.5);
      expect(result.gpa, 3.5);
      expect(result.evaluations.where((e) => e.includedInGpa).length, 1);
    });

    test('rounds GPA to two decimals correctly', () {
      final draft = TranscriptDraft(
        studentInfo: const StudentInfo(name: 'Round Check'),
        courses: const [
          CourseEntry(id: '1', title: 'A', creditHours: 1, marks: 84), // 3.9
          CourseEntry(id: '2', title: 'B', creditHours: 2, marks: 50), // 1.0
        ],
      );

      final result = service.evaluate(draft, scale);

      // (3.9 + 2.0) / 3 = 1.966666... => 1.97
      expect(result.gpa, 1.97);
      expect(result.status, 'Review');
    });
  });
}

