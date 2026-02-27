import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../pdf/pdf_actions.dart';
import '../../models/app_state.dart';
import '../../models/subject_template.dart';
import '../../models/transcript_record.dart';
import '../../services/app_controller.dart';
import '../../services/gpa_calculator_service.dart';
import '../../services/service_providers.dart';
import 'course_editor_list.dart';
import 'student_info_form.dart';
import 'transcript_preview_card.dart';

class TranscriptScreen extends ConsumerStatefulWidget {
  const TranscriptScreen({super.key});

  @override
  ConsumerState<TranscriptScreen> createState() => _TranscriptScreenState();
}

class _TranscriptScreenState extends ConsumerState<TranscriptScreen> {
  static const _uuid = Uuid();

  int _mobileStepIndex = 0;
  bool _busy = false;
  DateTime _previewGeneratedAt = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final appStateAsync = ref.watch(appControllerProvider);
    return appStateAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Failed to load draft: $error')),
      data: (appState) {
        final gpaService = ref.watch(gpaCalculatorServiceProvider);
        final computation = gpaService.evaluate(appState.draft, appState.gradingScale);
        final evaluationsById = {
          for (final e in computation.evaluations) e.course.id: e,
        };

        final leftColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TopActionsCard(
              templates: appState.templates,
              onLoadSample: _busy
                  ? null
                  : () => ref.read(appControllerProvider.notifier).loadSampleData(),
              onClear: _busy
                  ? null
                  : () => ref.read(appControllerProvider.notifier).clearDraft(),
              onQuickAppendTemplate: _busy
                  ? null
                  : (templateId) => ref
                      .read(appControllerProvider.notifier)
                      .loadTemplateIntoDraft(templateId, append: true),
              onLoadTemplate: _busy
                  ? null
                  : (templateId) => ref
                      .read(appControllerProvider.notifier)
                      .loadTemplateIntoDraft(templateId),
            ),
            const SizedBox(height: 12),
            StudentInfoFormCard(
              value: appState.draft.studentInfo,
              onChanged: (info) =>
                  ref.read(appControllerProvider.notifier).updateStudentInfo(info),
            ),
            const SizedBox(height: 12),
            CourseEditorListCard(
              courses: appState.draft.courses,
              evaluationByCourseId: evaluationsById,
              onAddCourse: () => ref.read(appControllerProvider.notifier).addCourse(),
              onCourseChanged: (course) => ref
                  .read(appControllerProvider.notifier)
                  .updateCourse(course.id, course),
              onRemoveCourse: (courseId) =>
                  ref.read(appControllerProvider.notifier).removeCourse(courseId),
              onMoveUp: (index) =>
                  ref.read(appControllerProvider.notifier).reorderCourse(index, index - 1),
              onMoveDown: (index) =>
                  ref.read(appControllerProvider.notifier).reorderCourse(index, index + 2),
            ),
          ],
        );

        final preview = TranscriptPreviewCard(
          draft: appState.draft,
          computation: computation,
          generatedAt: _previewGeneratedAt,
          isBusy: _busy,
          lastSavedPdfPath: appState.lastSavedPdfPath,
          onSavePdf: () => _generateSavePdf(
            context: context,
            appState: appState,
            computation: computation,
          ),
          onPrintPdf: () => _printPdf(
            context: context,
            appState: appState,
            computation: computation,
          ),
          onOpenSavedFile: (appState.lastSavedPdfPath ?? '').isEmpty
              ? null
              : () => ref
                  .read(fileServiceProvider)
                  .openFile(appState.lastSavedPdfPath!),
          onShareSavedFile: (appState.lastSavedPdfPath ?? '').isEmpty
              ? null
              : () => ref.read(fileServiceProvider).shareFile(
                    appState.lastSavedPdfPath!,
                    text: AppConstants.unofficialDisclaimer,
                  ),
        );

        final screenWidth = MediaQuery.sizeOf(context).width;
        final isWide = screenWidth >= 1150;
        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 11,
                  child: SingleChildScrollView(child: leftColumn),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 10,
                  child: SingleChildScrollView(child: preview),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: const Color(0xFF0B5D69),
                  ),
            ),
            child: Stepper(
              margin: EdgeInsets.zero,
              physics: const ClampingScrollPhysics(),
              currentStep: _mobileStepIndex,
              onStepTapped: (index) => setState(() => _mobileStepIndex = index),
              controlsBuilder: (context, details) {
                final isLast = _mobileStepIndex == 2;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: isLast
                          ? null
                          : () => setState(() => _mobileStepIndex += 1),
                      child: const Text('Next'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _mobileStepIndex == 0
                          ? null
                          : () => setState(() => _mobileStepIndex -= 1),
                      child: const Text('Back'),
                    ),
                  ],
                );
              },
              steps: [
                Step(
                  title: const Text('Info'),
                  isActive: _mobileStepIndex >= 0,
                  content: Column(
                    children: [
                      _TopActionsCard(
                        templates: appState.templates,
                        onLoadSample: _busy
                            ? null
                            : () => ref
                                .read(appControllerProvider.notifier)
                                .loadSampleData(),
                        onClear: _busy
                            ? null
                            : () =>
                                ref.read(appControllerProvider.notifier).clearDraft(),
                        onQuickAppendTemplate: _busy
                            ? null
                            : (templateId) => ref
                                .read(appControllerProvider.notifier)
                                .loadTemplateIntoDraft(templateId, append: true),
                        onLoadTemplate: _busy
                            ? null
                            : (templateId) => ref
                                .read(appControllerProvider.notifier)
                                .loadTemplateIntoDraft(templateId),
                      ),
                      const SizedBox(height: 12),
                      StudentInfoFormCard(
                        value: appState.draft.studentInfo,
                        onChanged: (info) => ref
                            .read(appControllerProvider.notifier)
                            .updateStudentInfo(info),
                      ),
                    ],
                  ),
                ),
                Step(
                  title: const Text('Courses'),
                  isActive: _mobileStepIndex >= 1,
                  content: CourseEditorListCard(
                    courses: appState.draft.courses,
                    evaluationByCourseId: evaluationsById,
                    onAddCourse: () =>
                        ref.read(appControllerProvider.notifier).addCourse(),
                    onCourseChanged: (course) => ref
                        .read(appControllerProvider.notifier)
                        .updateCourse(course.id, course),
                    onRemoveCourse: (courseId) => ref
                        .read(appControllerProvider.notifier)
                        .removeCourse(courseId),
                    onMoveUp: (index) => ref
                        .read(appControllerProvider.notifier)
                        .reorderCourse(index, index - 1),
                    onMoveDown: (index) => ref
                        .read(appControllerProvider.notifier)
                        .reorderCourse(index, index + 2),
                  ),
                ),
                Step(
                  title: const Text('Preview'),
                  isActive: _mobileStepIndex >= 2,
                  content: preview,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _generateSavePdf({
    required BuildContext context,
    required AppState appState,
    required GpaComputation computation,
  }) async {
    if (_busy) return;
    if (!computation.canGeneratePdf) {
      _showValidationDialog(context, computation.validationErrors);
      return;
    }
    setState(() {
      _busy = true;
      _previewGeneratedAt = DateTime.now();
    });
    try {
      final pdfService = ref.read(pdfGeneratorServiceProvider);
      final fileService = ref.read(fileServiceProvider);
      final bytes = await pdfService.buildTranscriptPdf(
        draft: appState.draft,
        computation: computation,
        generatedAt: _previewGeneratedAt,
      );
      final path = await fileService.savePdfBytes(
        bytes: bytes,
        suggestedFileName: PdfActions.buildFileName(
          info: appState.draft.studentInfo,
          at: _previewGeneratedAt,
        ),
      );
      if (!context.mounted) return;
      if (path == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Save canceled')),
        );
        return;
      }

      final record = TranscriptRecord(
        id: _uuid.v4(),
        createdAtIso: DateTimeUtils.formatIso(_previewGeneratedAt),
        studentInfo: appState.draft.studentInfo,
        courses: List.of(appState.draft.courses),
        gpa: computation.gpa,
        includedCreditHours: computation.includedCreditHours,
        totalGradePoints: computation.totalGradePoints,
        status: computation.status,
        pdfPath: path,
      );
      await ref.read(appControllerProvider.notifier).addHistoryRecord(record);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF saved: $path'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => ref.read(fileServiceProvider).openFile(path),
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate PDF: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _printPdf({
    required BuildContext context,
    required AppState appState,
    required GpaComputation computation,
  }) async {
    if (_busy) return;
    if (!computation.canGeneratePdf) {
      _showValidationDialog(context, computation.validationErrors);
      return;
    }
    setState(() {
      _busy = true;
      _previewGeneratedAt = DateTime.now();
    });
    try {
      final bytes = await ref.read(pdfGeneratorServiceProvider).buildTranscriptPdf(
            draft: appState.draft,
            computation: computation,
            generatedAt: _previewGeneratedAt,
          );
      await ref.read(fileServiceProvider).printPdf(bytes);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Print failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _showValidationDialog(BuildContext context, List<String> errors) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cannot generate PDF'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Please fix the following issues:'),
                const SizedBox(height: 8),
                for (final e in errors) Text('- $e'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _TopActionsCard extends StatelessWidget {
  const _TopActionsCard({
    required this.templates,
    required this.onLoadSample,
    required this.onClear,
    required this.onQuickAppendTemplate,
    required this.onLoadTemplate,
  });

  final List<SubjectTemplate> templates;
  final VoidCallback? onLoadSample;
  final VoidCallback? onClear;
  final ValueChanged<String>? onQuickAppendTemplate;
  final ValueChanged<String>? onLoadTemplate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 480;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0E8EA)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onLoadSample,
                icon: const Icon(Icons.science_outlined),
                label: Text(compact ? 'Sample' : 'Load Sample Data'),
              ),
              PopupMenuButton<String>(
                enabled: onQuickAppendTemplate != null,
                onSelected: onQuickAppendTemplate,
                itemBuilder: (context) => [
                  for (final t in templates)
                    PopupMenuItem<String>(
                      value: t.id,
                      child: Text('Add: ${t.name}'),
                    ),
                ],
                child: _TemplateMenuTrigger(
                  icon: Icons.playlist_add_outlined,
                  label: compact ? 'Quick Add' : 'Quick Add from Template',
                ),
              ),
              PopupMenuButton<String>(
                enabled: onLoadTemplate != null,
                onSelected: onLoadTemplate,
                itemBuilder: (context) => [
                  for (final t in templates)
                    PopupMenuItem<String>(
                      value: t.id,
                      child: Text('Load: ${t.name}'),
                    ),
                ],
                child: _TemplateMenuTrigger(
                  icon: Icons.download_outlined,
                  label: compact ? 'Load' : 'Load Template',
                ),
              ),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.refresh_outlined),
                label: Text(compact ? 'Clear' : 'Clear Draft'),
              ),
              const SizedBox(width: 6),
              Text(
                compact ? 'UNOFFICIAL ONLY' : AppConstants.unofficialDisclaimer,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TemplateMenuTrigger extends StatelessWidget {
  const _TemplateMenuTrigger({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD3DEE1)),
        color: Colors.white,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down, size: 18),
        ],
      ),
    );
  }
}

