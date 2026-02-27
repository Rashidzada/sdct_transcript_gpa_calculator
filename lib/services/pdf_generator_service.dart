import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/constants/app_constants.dart';
import '../core/utils/date_time_utils.dart';
import '../models/course_entry.dart';
import '../models/transcript_draft.dart';
import 'gpa_calculator_service.dart';

class PdfGeneratorService {
  Future<Uint8List> buildTranscriptPdf({
    required TranscriptDraft draft,
    required GpaComputation computation,
    required DateTime generatedAt,
  }) async {
    final doc = pw.Document(title: AppConstants.appName);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(22),
        build: (context) {
          return pw.Stack(
            children: [
              pw.Positioned.fill(
                child: pw.Center(
                  child: pw.Transform.rotate(
                    angle: -0.62,
                    child: pw.Opacity(
                      opacity: 0.10,
                      child: pw.Text(
                        AppConstants.watermarkText,
                        style: pw.TextStyle(
                          fontSize: 72,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.red900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(draft),
                  pw.SizedBox(height: 10),
                  _buildStudentBlock(draft),
                  pw.SizedBox(height: 10),
                  _buildCourseTable(computation),
                  pw.SizedBox(height: 10),
                  _buildFooter(computation, generatedAt),
                ],
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  pw.Widget _buildHeader(TranscriptDraft draft) {
    final info = draft.studentInfo;
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            AppConstants.universityName,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            AppConstants.affiliatedCollege,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'TRANSCRIPT (UNOFFICIAL)',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 14,
              color: PdfColors.red700,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Program: ${info.program.isEmpty ? '-' : info.program}    Session: ${info.session.isEmpty ? '-' : info.session}',
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
          pw.Text(
            'Semester: ${info.semesterTitle.isEmpty ? '-' : info.semesterTitle}',
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildStudentBlock(TranscriptDraft draft) {
    final i = draft.studentInfo;
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
      child: pw.Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          _kv('Name', i.name),
          _kv('Father Name', i.fatherName),
          _kv('Roll No', i.rollNo),
          _kv('Registration No', i.registrationNo),
        ],
      ),
    );
  }

  pw.Widget _kv(String k, String v) {
    return pw.Container(
      width: 250,
      child: pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: '$k: ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            ),
            pw.TextSpan(text: v.isEmpty ? '-' : v, style: const pw.TextStyle(fontSize: 9)),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildCourseTable(GpaComputation computation) {
    final headers = ['Course', 'CH', 'Marks%', 'Grade', 'Value(GP)', 'GPxCH'];
    final data = [
      for (final row in computation.evaluations)
        [
          row.course.title.isEmpty ? '-' : row.course.title,
          '${row.course.creditHours}',
          row.course.gradeType == CourseGradeType.normal
              ? (row.course.marks?.toString() ?? '-')
              : row.course.gradeType.label,
          row.letterGrade,
          row.gradePoint?.toStringAsFixed(1) ?? '-',
          row.gpxCh?.toStringAsFixed(2) ?? '-',
        ],
    ];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
      cellStyle: const pw.TextStyle(fontSize: 8),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
      cellAlignment: pw.Alignment.centerLeft,
      columnWidths: {
        0: const pw.FlexColumnWidth(4.2),
        1: const pw.FlexColumnWidth(0.8),
        2: const pw.FlexColumnWidth(1.0),
        3: const pw.FlexColumnWidth(0.8),
        4: const pw.FlexColumnWidth(1.0),
        5: const pw.FlexColumnWidth(1.1),
      },
    );
  }

  pw.Widget _buildFooter(GpaComputation computation, DateTime generatedAt) {
    final details = [
      ['Total Credit Hours (Included)', '${computation.includedCreditHours}'],
      ['Total Grade Points Σ(GPxCH)', computation.totalGradePoints.toStringAsFixed(2)],
      ['GPA', computation.gpa.toStringAsFixed(2)],
      ['Status', computation.status],
      ['Generated', DateTimeUtils.formatDisplay(generatedAt)],
    ];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
          child: pw.Column(
            children: [
              for (final row in details)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          row[0],
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      pw.Text(row[1], style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          color: PdfColors.red50,
          child: pw.Text(
            AppConstants.unofficialDisclaimer,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.red800,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }
}
