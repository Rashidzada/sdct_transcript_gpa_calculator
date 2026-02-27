import 'course_entry.dart';
import 'grading_scale_row.dart';
import 'subject_template.dart';
import 'transcript_draft.dart';
import 'transcript_record.dart';

class AppState {
  const AppState({
    required this.gradingScale,
    required this.scaleLocked,
    required this.templates,
    required this.draft,
    required this.history,
    this.lastSavedPdfPath,
    this.lastActionMessage,
  });

  final List<GradingScaleRow> gradingScale;
  final bool scaleLocked;
  final List<SubjectTemplate> templates;
  final TranscriptDraft draft;
  final List<TranscriptRecord> history;
  final String? lastSavedPdfPath;
  final String? lastActionMessage;

  AppState copyWith({
    List<GradingScaleRow>? gradingScale,
    bool? scaleLocked,
    List<SubjectTemplate>? templates,
    TranscriptDraft? draft,
    List<TranscriptRecord>? history,
    String? lastSavedPdfPath,
    bool clearLastSavedPdfPath = false,
    String? lastActionMessage,
    bool clearLastActionMessage = false,
  }) {
    return AppState(
      gradingScale: gradingScale ?? this.gradingScale,
      scaleLocked: scaleLocked ?? this.scaleLocked,
      templates: templates ?? this.templates,
      draft: draft ?? this.draft,
      history: history ?? this.history,
      lastSavedPdfPath:
          clearLastSavedPdfPath ? null : (lastSavedPdfPath ?? this.lastSavedPdfPath),
      lastActionMessage:
          clearLastActionMessage ? null : (lastActionMessage ?? this.lastActionMessage),
    );
  }

  static AppState empty() {
    return const AppState(
      gradingScale: [],
      scaleLocked: false,
      templates: [],
      draft: TranscriptDraft(
        courses: [
          CourseEntry(id: 'seed_course_1'),
        ],
      ),
      history: [],
    );
  }
}

