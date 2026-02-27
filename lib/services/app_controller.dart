import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/default_grading_scale.dart';
import '../core/constants/default_templates.dart';
import '../core/utils/date_time_utils.dart';
import '../models/app_state.dart';
import '../models/course_entry.dart';
import '../models/student_info.dart';
import '../models/subject_template.dart';
import '../models/transcript_draft.dart';
import '../models/transcript_record.dart';
import '../storage/app_repository.dart';
import '../storage/app_storage.dart';

final appRepositoryProvider = Provider<AppRepository>((ref) {
  return AppRepository(AppStorage.instance);
});

final appControllerProvider =
    AsyncNotifierProvider<AppController, AppState>(AppController.new);

class AppController extends AsyncNotifier<AppState> {
  static const _uuid = Uuid();

  AppRepository get _repo => ref.read(appRepositoryProvider);

  @override
  Future<AppState> build() async {
    final gradingScale = await _repo.loadGradingScale();
    final templates = await _repo.loadTemplates();
    final history = await _repo.loadHistory();
    final scaleLocked = await _repo.loadScaleLock();
    final savedDraft = await _repo.loadDraft();

    return AppState(
      gradingScale: gradingScale,
      scaleLocked: scaleLocked,
      templates: templates,
      draft: savedDraft ?? _defaultDraft(),
      history: history,
    );
  }

  TranscriptDraft _defaultDraft() {
    return TranscriptDraft(
      studentInfo: const StudentInfo(
        program: 'BS Computer Science',
        session: '2025-2029',
        semesterTitle: 'Semester-I Fall',
      ),
      courses: [_emptyCourse()],
      lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
    );
  }

  CourseEntry _emptyCourse() => CourseEntry(id: _uuid.v4());

  Future<void> _apply(
    AppState next, {
    bool draft = false,
    bool grading = false,
    bool templates = false,
    bool history = false,
    bool scaleLock = false,
  }) async {
    state = AsyncData(next);
    final writes = <Future<void>>[];
    if (draft) writes.add(_repo.saveDraft(next.draft));
    if (grading) writes.add(_repo.saveGradingScale(next.gradingScale));
    if (templates) writes.add(_repo.saveTemplates(next.templates));
    if (history) writes.add(_repo.saveHistory(next.history));
    if (scaleLock) writes.add(_repo.saveScaleLock(next.scaleLocked));
    if (writes.isNotEmpty) await Future.wait(writes);
  }

  Future<void> clearLastMessage() async {
    if (!state.hasValue) return;
    state = AsyncData(state.requireValue.copyWith(clearLastActionMessage: true));
  }

  Future<void> setLastSavedPdfPath(String? path) async {
    if (!state.hasValue) return;
    await _apply(state.requireValue.copyWith(lastSavedPdfPath: path));
  }

  Future<void> updateStudentInfo(StudentInfo info) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    await _apply(
      current.copyWith(
        draft: current.draft.copyWith(
          studentInfo: info,
          lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
        ),
      ),
      draft: true,
    );
  }

  Future<void> addCourse() async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    await _apply(
      current.copyWith(
        draft: current.draft.copyWith(
          courses: [...current.draft.courses, _emptyCourse()],
          lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
        ),
      ),
      draft: true,
    );
  }

  Future<void> updateCourse(String courseId, CourseEntry updated) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final courses = [
      for (final c in current.draft.courses) if (c.id == courseId) updated else c,
    ];
    await _apply(
      current.copyWith(
        draft: current.draft.copyWith(
          courses: courses,
          lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
        ),
      ),
      draft: true,
    );
  }

  Future<void> removeCourse(String courseId) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final courses = current.draft.courses.where((c) => c.id != courseId).toList();
    if (courses.isEmpty) courses.add(_emptyCourse());
    await _apply(
      current.copyWith(
        draft: current.draft.copyWith(
          courses: courses,
          lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
        ),
      ),
      draft: true,
    );
  }

  Future<void> reorderCourse(int oldIndex, int newIndex) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final courses = [...current.draft.courses];
    if (newIndex > oldIndex) newIndex -= 1;
    final item = courses.removeAt(oldIndex);
    courses.insert(newIndex, item);
    await _apply(
      current.copyWith(
        draft: current.draft.copyWith(
          courses: courses,
          lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
        ),
      ),
      draft: true,
    );
  }

  Future<void> clearDraft() async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    await _apply(
      current.copyWith(
        draft: _defaultDraft(),
        lastActionMessage: 'Draft cleared',
      ),
      draft: true,
    );
  }

  Future<void> loadSampleData() async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final sample = TranscriptDraft(
      studentInfo: const StudentInfo(
        name: 'Muhammad Ahmad',
        fatherName: 'Sajjad Khan',
        rollNo: 'BCS-24-018',
        registrationNo: 'UOS/SDCT/2024/018',
        program: 'BS Computer Science',
        session: '2024-2028',
        semesterTitle: 'Semester-I Fall',
      ),
      courses: [
        CourseEntry(
          id: _uuid.v4(),
          title: 'Programming Fundamentals',
          creditHours: 3,
          marks: 84,
          tag: 'Core',
        ),
        CourseEntry(
          id: _uuid.v4(),
          title: 'Programming Fundamentals Lab',
          creditHours: 1,
          marks: 88,
          tag: 'Core',
        ),
        CourseEntry(
          id: _uuid.v4(),
          title: 'Calculus and Analytical Geometry',
          creditHours: 3,
          marks: 73,
          tag: 'Core',
        ),
        CourseEntry(
          id: _uuid.v4(),
          title: 'English Composition',
          creditHours: 3,
          marks: 69,
          tag: 'General',
        ),
        CourseEntry(
          id: _uuid.v4(),
          title: 'Islamic Studies / Ethics',
          creditHours: 2,
          marks: 77,
          tag: 'General',
        ),
      ],
      lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
    );
    await _apply(
      current.copyWith(
        draft: sample,
        lastActionMessage: 'Sample data loaded',
      ),
      draft: true,
    );
  }

  Future<void> loadTemplateIntoDraft(String templateId, {bool append = false}) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final template = current.templates.firstWhereOrNull((t) => t.id == templateId);
    if (template == null) return;

    final mapped = [
      for (final s in template.subjects)
        CourseEntry(
          id: _uuid.v4(),
          title: s.title,
          creditHours: s.creditHours,
          ignoreInGpa: !s.includeInGpa,
          tag: s.tag,
        ),
    ];
    final nextCourses = append
        ? [...current.draft.courses, ...mapped]
        : (mapped.isEmpty ? [_emptyCourse()] : mapped);
    await _apply(
      current.copyWith(
        draft: current.draft.copyWith(
          studentInfo: current.draft.studentInfo.copyWith(program: template.name),
          courses: nextCourses,
          lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
        ),
        lastActionMessage: append ? 'Template added to draft' : 'Template loaded',
      ),
      draft: true,
    );
  }

  Future<void> setDraftFromRecord(String recordId) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final record = current.history.firstWhereOrNull((r) => r.id == recordId);
    if (record == null) return;
    final draft = TranscriptDraft(
      studentInfo: record.studentInfo,
      courses: [
        for (final c in record.courses) c.copyWith(id: _uuid.v4()),
      ],
      lastUpdatedAtIso: DateTimeUtils.formatIso(DateTime.now()),
    );
    await _apply(
      current.copyWith(
        draft: draft,
        lastActionMessage: 'History record loaded into draft',
      ),
      draft: true,
    );
  }

  Future<void> addHistoryRecord(TranscriptRecord record) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    await _apply(
      current.copyWith(
        history: [record, ...current.history],
        lastSavedPdfPath: record.pdfPath,
        lastActionMessage: 'Transcript saved to history',
      ),
      history: true,
    );
  }

  Future<void> updateHistoryPdfPath(String recordId, String pdfPath) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final nextHistory = [
      for (final r in current.history)
        if (r.id == recordId) r.copyWith(pdfPath: pdfPath) else r,
    ];
    await _apply(
      current.copyWith(
        history: nextHistory,
        lastSavedPdfPath: pdfPath,
      ),
      history: true,
    );
  }

  Future<void> deleteHistoryRecord(String recordId) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    await _apply(
      current.copyWith(
        history: current.history.where((r) => r.id != recordId).toList(),
        lastActionMessage: 'History record deleted',
      ),
      history: true,
    );
  }

  Future<void> duplicateRecordAsTemplate(String recordId) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final record = current.history.firstWhereOrNull((r) => r.id == recordId);
    if (record == null) return;
    final template = SubjectTemplate(
      id: _uuid.v4(),
      name: '${record.studentInfo.program.isEmpty ? 'Transcript' : record.studentInfo.program} Template',
      builtIn: false,
      subjects: [
        for (final c in record.courses)
          TemplateSubject(
            id: _uuid.v4(),
            title: c.title,
            creditHours: c.creditHours,
            includeInGpa: c.gradeType == CourseGradeType.normal && !c.ignoreInGpa,
            tag: c.tag,
          ),
      ],
    );
    await _apply(
      current.copyWith(
        templates: [template, ...current.templates],
        lastActionMessage: 'Template created from history',
      ),
      templates: true,
    );
  }

  Future<void> replaceTemplates(List<SubjectTemplate> templates) async {
    if (!state.hasValue) return;
    await _apply(
      state.requireValue.copyWith(
        templates: templates,
        lastActionMessage: 'Templates saved',
      ),
      templates: true,
    );
  }

  Future<void> addTemplate(SubjectTemplate template) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    await _apply(
      current.copyWith(
        templates: [template, ...current.templates],
        lastActionMessage: 'Template added',
      ),
      templates: true,
    );
  }

  Future<void> updateTemplate(SubjectTemplate template) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    final nextTemplates = [
      for (final t in current.templates) if (t.id == template.id) template else t,
    ];
    await _apply(
      current.copyWith(
        templates: nextTemplates,
        lastActionMessage: 'Template updated',
      ),
      templates: true,
    );
  }

  Future<void> deleteTemplate(String templateId) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    await _apply(
      current.copyWith(
        templates: current.templates.where((t) => t.id != templateId).toList(),
        lastActionMessage: 'Template deleted',
      ),
      templates: true,
    );
  }

  Future<void> resetTemplatesToDefault() async {
    if (!state.hasValue) return;
    await _apply(
      state.requireValue.copyWith(
        templates: DefaultTemplates.templates(),
        lastActionMessage: 'Templates reset to default',
      ),
      templates: true,
    );
  }

  Future<void> toggleScaleLock(bool value) async {
    if (!state.hasValue) return;
    await _apply(
      state.requireValue.copyWith(
        scaleLocked: value,
        lastActionMessage: value ? 'Scale locked' : 'Scale unlocked',
      ),
      scaleLock: true,
    );
  }

  Future<void> updateGradingScaleValue(int score, double gradePoint) async {
    if (!state.hasValue) return;
    final current = state.requireValue;
    if (current.scaleLocked) return;
    await _apply(
      current.copyWith(
        gradingScale: [
          for (final row in current.gradingScale)
            if (row.score == score) row.copyWith(gradePoint: gradePoint) else row,
        ],
        lastActionMessage: 'Grading scale updated',
      ),
      grading: true,
    );
  }

  Future<void> resetGradingScale() async {
    if (!state.hasValue) return;
    await _apply(
      state.requireValue.copyWith(
        gradingScale: DefaultGradingScale.rows(),
        lastActionMessage: 'Grading scale reset to default',
      ),
      grading: true,
    );
  }
}

extension _IterableX<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final item in this) {
      if (test(item)) return item;
    }
    return null;
  }
}

