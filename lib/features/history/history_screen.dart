import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../pdf/pdf_actions.dart';
import '../../models/transcript_draft.dart';
import '../../models/transcript_record.dart';
import '../../services/app_controller.dart';
import '../../services/service_providers.dart';
import '../../widgets/section_card.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _search = TextEditingController();
  String _searchText = '';
  final Set<String> _busyIds = <String>{};

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      setState(() => _searchText = _search.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appStateAsync = ref.watch(appControllerProvider);
    return appStateAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (appState) {
        final records = appState.history.where(_matchesQuery).toList();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                title: 'History',
                subtitle: 'Search, open, regenerate, duplicate, and delete saved transcript checks',
                child: Column(
                  children: [
                    TextField(
                      controller: _search,
                      decoration: const InputDecoration(
                        labelText: 'Search by name / roll no / registration no',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StatPill(label: 'Total Records', value: '${appState.history.length}'),
                        _StatPill(label: 'Filtered', value: '${records.length}'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: records.isEmpty
                    ? const Card(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('No history records found'),
                          ),
                        ),
                      )
                    : Card(
                        child: ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: records.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final record = records[index];
                            final busy = _busyIds.contains(record.id);
                            return _HistoryRecordCard(
                              record: record,
                              isBusy: busy,
                              onLoadToDraft: () => ref
                                  .read(appControllerProvider.notifier)
                                  .setDraftFromRecord(record.id),
                              onOpenSavedFile: () => _openSavedFile(context, record),
                              onRegeneratePdf: () => _regeneratePdf(context, record),
                              onDuplicateAsTemplate: () => ref
                                  .read(appControllerProvider.notifier)
                                  .duplicateRecordAsTemplate(record.id),
                              onDelete: () => ref
                                  .read(appControllerProvider.notifier)
                                  .deleteHistoryRecord(record.id),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _matchesQuery(TranscriptRecord record) {
    if (_searchText.isEmpty) return true;
    final i = record.studentInfo;
    final haystack = [
      i.name,
      i.rollNo,
      i.registrationNo,
      i.fatherName,
      i.program,
    ].join(' ').toLowerCase();
    return haystack.contains(_searchText);
  }

  Future<void> _openSavedFile(BuildContext context, TranscriptRecord record) async {
    final path = record.pdfPath;
    if (path == null || path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved PDF path for this record')),
      );
      return;
    }
    if (!await File(path).exists()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File not found: $path')),
      );
      return;
    }
    await ref.read(fileServiceProvider).openFile(path);
  }

  Future<void> _regeneratePdf(BuildContext context, TranscriptRecord record) async {
    if (_busyIds.contains(record.id)) return;
    setState(() => _busyIds.add(record.id));
    try {
      final appState = ref.read(appControllerProvider).requireValue;
      final draft = TranscriptDraft(
        studentInfo: record.studentInfo,
        courses: record.courses,
      );
      final computation = ref
          .read(gpaCalculatorServiceProvider)
          .evaluate(draft, appState.gradingScale);
      if (!computation.canGeneratePdf) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Record has invalid/missing data for PDF generation')),
        );
        return;
      }

      final now = DateTime.now();
      final bytes = await ref.read(pdfGeneratorServiceProvider).buildTranscriptPdf(
            draft: draft,
            computation: computation,
            generatedAt: now,
          );
      final path = await ref.read(fileServiceProvider).savePdfBytes(
            bytes: bytes,
            suggestedFileName: PdfActions.buildFileName(
              info: record.studentInfo,
              at: now,
            ),
          );
      if (path == null) return;
      await ref.read(appControllerProvider.notifier).updateHistoryPdfPath(record.id, path);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Regenerated and saved: $path'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => ref.read(fileServiceProvider).openFile(path),
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Regeneration failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyIds.remove(record.id));
    }
  }
}

class _HistoryRecordCard extends StatelessWidget {
  const _HistoryRecordCard({
    required this.record,
    required this.isBusy,
    required this.onLoadToDraft,
    required this.onOpenSavedFile,
    required this.onRegeneratePdf,
    required this.onDuplicateAsTemplate,
    required this.onDelete,
  });

  final TranscriptRecord record;
  final bool isBusy;
  final VoidCallback onLoadToDraft;
  final VoidCallback onOpenSavedFile;
  final VoidCallback onRegeneratePdf;
  final VoidCallback onDuplicateAsTemplate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final info = record.studentInfo;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E8EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  info.name.isEmpty ? '(No Name)' : info.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              _StatusBadge(status: record.status),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _MetaText(label: 'Roll', value: info.rollNo),
              _MetaText(label: 'Reg', value: info.registrationNo),
              _MetaText(label: 'Program', value: info.program),
              _MetaText(label: 'GPA', value: record.gpa.toStringAsFixed(2)),
              _MetaText(
                label: 'Generated',
                value: DateTimeUtils.formatDisplay(DateTime.parse(record.createdAtIso)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppConstants.unofficialDisclaimer,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: isBusy ? null : onLoadToDraft,
                icon: const Icon(Icons.drive_file_move_outline),
                label: const Text('Load to Draft'),
              ),
              OutlinedButton.icon(
                onPressed: isBusy ? null : onOpenSavedFile,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open PDF'),
              ),
              FilledButton.icon(
                onPressed: isBusy ? null : onRegeneratePdf,
                icon: isBusy
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined),
                label: Text(isBusy ? 'Working...' : 'Regenerate PDF'),
              ),
              OutlinedButton.icon(
                onPressed: isBusy ? null : onDuplicateAsTemplate,
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Duplicate as Template'),
              ),
              OutlinedButton.icon(
                onPressed: isBusy ? null : onDelete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black87),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: value.isEmpty ? '-' : value),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final promoted = status.toLowerCase() == 'promoted';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: promoted ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: promoted ? Colors.green.shade200 : Colors.orange.shade200,
        ),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: promoted ? Colors.green.shade700 : Colors.orange.shade800,
            ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFDCE8EA)),
      ),
      child: Text('$label: $value'),
    );
  }
}
