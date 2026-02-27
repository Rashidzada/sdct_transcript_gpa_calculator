import 'dart:convert';

import '../core/constants/app_constants.dart';
import '../core/constants/default_grading_scale.dart';
import '../core/constants/default_templates.dart';
import '../models/grading_scale_row.dart';
import '../models/subject_template.dart';
import '../models/transcript_draft.dart';
import '../models/transcript_record.dart';
import 'app_storage.dart';

class AppRepository {
  AppRepository(this._storage);

  final AppStorage _storage;

  static const _gradingScaleKey = 'grading_scale';
  static const _scaleLockKey = 'scale_lock';
  static const _templatesKey = 'templates';
  static const _historyKey = 'history';
  static const _draftKey = 'draft';

  Future<List<GradingScaleRow>> loadGradingScale() async {
    final raw = _storage.box(AppConstants.settingsBox).get(_gradingScaleKey);
    if (raw == null || raw.isEmpty) {
      final defaults = DefaultGradingScale.rows();
      await saveGradingScale(defaults);
      return defaults;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => GradingScaleRow.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveGradingScale(List<GradingScaleRow> rows) async {
    final payload = jsonEncode(rows.map((e) => e.toJson()).toList());
    await _storage.box(AppConstants.settingsBox).put(_gradingScaleKey, payload);
  }

  Future<bool> loadScaleLock() async {
    final raw = _storage.box(AppConstants.settingsBox).get(_scaleLockKey);
    return raw == 'true';
  }

  Future<void> saveScaleLock(bool value) async {
    await _storage
        .box(AppConstants.settingsBox)
        .put(_scaleLockKey, value.toString());
  }

  Future<List<SubjectTemplate>> loadTemplates() async {
    final raw = _storage.box(AppConstants.templatesBox).get(_templatesKey);
    if (raw == null || raw.isEmpty) {
      final defaults = DefaultTemplates.templates();
      await saveTemplates(defaults);
      return defaults;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SubjectTemplate.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveTemplates(List<SubjectTemplate> templates) async {
    final payload = jsonEncode(templates.map((e) => e.toJson()).toList());
    await _storage.box(AppConstants.templatesBox).put(_templatesKey, payload);
  }

  Future<List<TranscriptRecord>> loadHistory() async {
    final raw = _storage.box(AppConstants.historyBox).get(_historyKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => TranscriptRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveHistory(List<TranscriptRecord> records) async {
    final payload = jsonEncode(records.map((e) => e.toJson()).toList());
    await _storage.box(AppConstants.historyBox).put(_historyKey, payload);
  }

  Future<TranscriptDraft?> loadDraft() async {
    final raw = _storage.box(AppConstants.draftsBox).get(_draftKey);
    if (raw == null || raw.isEmpty) return null;
    return TranscriptDraft.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> saveDraft(TranscriptDraft draft) async {
    await _storage
        .box(AppConstants.draftsBox)
        .put(_draftKey, jsonEncode(draft.toJson()));
  }
}

