import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../models/course_entry.dart';
import '../../models/transcript_draft.dart';
import '../../services/gpa_calculator_service.dart';
import '../../widgets/section_card.dart';

class TranscriptPreviewCard extends StatelessWidget {
  const TranscriptPreviewCard({
    super.key,
    required this.draft,
    required this.computation,
    required this.generatedAt,
    required this.onSavePdf,
    required this.onPrintPdf,
    this.onOpenSavedFile,
    this.onShareSavedFile,
    this.lastSavedPdfPath,
    this.isBusy = false,
  });

  final TranscriptDraft draft;
  final GpaComputation computation;
  final DateTime generatedAt;
  final Future<void> Function() onSavePdf;
  final Future<void> Function() onPrintPdf;
  final Future<void> Function()? onOpenSavedFile;
  final Future<void> Function()? onShareSavedFile;
  final String? lastSavedPdfPath;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final info = draft.studentInfo;
    final validations = computation.validationErrors;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 420;

    return SectionCard(
      title: 'Preview (Transcript-style)',
      subtitle: 'UNOFFICIAL / verification only',
      trailing: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: isBusy ? null : onPrintPdf,
            icon: const Icon(Icons.print_outlined),
            label: Text(compact ? 'Print' : 'Print PDF'),
          ),
          FilledButton.icon(
            onPressed: isBusy ? null : onSavePdf,
            icon: isBusy
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(
              isBusy ? 'Working...' : (compact ? 'Save PDF' : 'Generate PDF'),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (validations.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .errorContainer
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .error
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fix these issues before PDF generation',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  for (final error in validations.take(5))
                    Text('- $error', style: Theme.of(context).textTheme.bodySmall),
                  if (validations.length > 5)
                    Text(
                      '- +${validations.length - 5} more',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          AspectRatio(
            aspectRatio: 1 / math.sqrt2,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0E8EA)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x11000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Center(
                      child: Transform.rotate(
                        angle: -0.6,
                        child: Text(
                          AppConstants.watermarkText,
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                color: Colors.red.withValues(alpha: 0.10),
                                fontWeight: FontWeight.w900,
                                letterSpacing: 6,
                              ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _HeaderBlock(
                            program: info.program,
                            session: info.session,
                            semesterTitle: info.semesterTitle,
                          ),
                          const SizedBox(height: 10),
                          _StudentInfoBlock(draft: draft),
                          const SizedBox(height: 10),
                          _CourseTable(computation: computation),
                          const SizedBox(height: 10),
                          _FooterBlock(
                            computation: computation,
                            generatedAt: generatedAt,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if ((lastSavedPdfPath ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: screenWidth < 600 ? screenWidth - 80 : 520,
                  ),
                  child: Text(
                    'Saved: $lastSavedPdfPath',
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onOpenSavedFile != null)
                  TextButton.icon(
                    onPressed: isBusy ? null : onOpenSavedFile,
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Open'),
                  ),
                if (onShareSavedFile != null)
                  TextButton.icon(
                    onPressed: isBusy ? null : onShareSavedFile,
                    icon: const Icon(Icons.share_outlined, size: 16),
                    label: const Text('Share'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderBlock extends StatelessWidget {
  const _HeaderBlock({
    required this.program,
    required this.session,
    required this.semesterTitle,
  });

  final String program;
  final String session;
  final String semesterTitle;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
        );
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E8EA)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            AppConstants.universityName,
            textAlign: TextAlign.center,
            style: titleStyle,
          ),
          const SizedBox(height: 4),
          Text(
            AppConstants.affiliatedCollege,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'TRANSCRIPT (UNOFFICIAL)',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Colors.red.shade700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Program: ${program.isEmpty ? '-' : program}   |   Session: ${session.isEmpty ? '-' : session}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            'Semester: ${semesterTitle.isEmpty ? '-' : semesterTitle}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StudentInfoBlock extends StatelessWidget {
  const _StudentInfoBlock({required this.draft});

  final TranscriptDraft draft;

  @override
  Widget build(BuildContext context) {
    final info = draft.studentInfo;
    final items = <MapEntry<String, String>>[
      MapEntry('Name', info.name),
      MapEntry('Father Name', info.fatherName),
      MapEntry('Roll No', info.rollNo),
      MapEntry('Registration No', info.registrationNo),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = constraints.maxWidth < 620
            ? constraints.maxWidth
            : (constraints.maxWidth - 12) / 2;
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E8EA)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final entry in items)
                SizedBox(
                  width: itemWidth,
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.black87),
                      children: [
                        TextSpan(
                          text: '${entry.key}: ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: entry.value.isEmpty ? '-' : entry.value),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CourseTable extends StatelessWidget {
  const _CourseTable({required this.computation});

  final GpaComputation computation;

  @override
  Widget build(BuildContext context) {
    final headerStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: const Color(0xFF14353B),
        );
    final cellStyle = Theme.of(context).textTheme.bodySmall;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E8EA)),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 560),
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: FlexColumnWidth(3.6),
              1: FlexColumnWidth(0.8),
              2: FlexColumnWidth(1.0),
              3: FlexColumnWidth(0.9),
              4: FlexColumnWidth(1.0),
              5: FlexColumnWidth(1.1),
            },
            border: TableBorder.symmetric(
              inside: const BorderSide(color: Color(0xFFEAEFF1)),
            ),
            children: [
              TableRow(
                decoration: const BoxDecoration(color: Color(0xFFF0F5F6)),
                children: [
                  _cell('Course', headerStyle),
                  _cell('CH', headerStyle, center: true),
                  _cell('Marks%', headerStyle, center: true),
                  _cell('Grade', headerStyle, center: true),
                  _cell('Value', headerStyle, center: true),
                  _cell('GPxCH', headerStyle, center: true),
                ],
              ),
              for (final eval in computation.evaluations)
                TableRow(
                  decoration: BoxDecoration(
                    color: eval.includedInGpa ? Colors.white : const Color(0xFFFCFCF1),
                  ),
                  children: [
                    _cell(eval.course.title.isEmpty ? '-' : eval.course.title, cellStyle),
                    _cell('${eval.course.creditHours}', cellStyle, center: true),
                    _cell(
                      eval.course.gradeType == CourseGradeType.normal
                          ? (eval.course.marks?.toString() ?? '-')
                          : eval.course.gradeType.label,
                      cellStyle,
                      center: true,
                    ),
                    _cell(eval.letterGrade, cellStyle, center: true),
                    _cell(
                      eval.gradePoint == null ? '-' : eval.gradePoint!.toStringAsFixed(1),
                      cellStyle,
                      center: true,
                    ),
                    _cell(
                      eval.gpxCh == null ? '-' : eval.gpxCh!.toStringAsFixed(2),
                      cellStyle,
                      center: true,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(String text, TextStyle? style, {bool center = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.left,
        style: style,
      ),
    );
  }
}

class _FooterBlock extends StatelessWidget {
  const _FooterBlock({
    required this.computation,
    required this.generatedAt,
  });

  final GpaComputation computation;
  final DateTime generatedAt;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Total Credit Hours (Included)', '${computation.includedCreditHours}'),
      ('Total Grade Points Sigma(GPxCH)', computation.totalGradePoints.toStringAsFixed(2)),
      ('GPA', computation.gpa.toStringAsFixed(2)),
      ('Status', computation.status),
      ('Generated date/time', DateTimeUtils.formatDisplay(generatedAt)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E8EA)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.$1,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      Text(row.$2, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade100),
          ),
          child: Text(
            AppConstants.unofficialDisclaimer,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.red.shade800,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
      ],
    );
  }
}
