import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/subject_template.dart';
import '../../services/app_controller.dart';
import '../../widgets/section_card.dart';

class TemplatesScreen extends ConsumerStatefulWidget {
  const TemplatesScreen({super.key});

  @override
  ConsumerState<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends ConsumerState<TemplatesScreen> {
  static const _uuid = Uuid();
  String? _selectedTemplateId;

  @override
  Widget build(BuildContext context) {
    final appStateAsync = ref.watch(appControllerProvider);
    return appStateAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (appState) {
        final templates = appState.templates;
        final selected = _resolveSelected(templates);
        final isWide = MediaQuery.sizeOf(context).width >= 1100;

        final listPanel = _TemplateListPanel(
          templates: templates,
          selectedTemplateId: selected?.id,
          onSelect: (id) => setState(() => _selectedTemplateId = id),
          onAddTemplate: _createTemplate,
          onResetDefaults: () =>
              ref.read(appControllerProvider.notifier).resetTemplatesToDefault(),
          onLoadTemplate: (id) =>
              ref.read(appControllerProvider.notifier).loadTemplateIntoDraft(id),
          onAppendTemplate: (id) => ref
              .read(appControllerProvider.notifier)
              .loadTemplateIntoDraft(id, append: true),
          onDeleteTemplate: (id) async {
            await ref.read(appControllerProvider.notifier).deleteTemplate(id);
            if (_selectedTemplateId == id) {
              setState(() => _selectedTemplateId = null);
            }
          },
          onRenameTemplate: _renameTemplate,
        );

        final editorPanel = selected == null
            ? const Card(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No template selected'),
                  ),
                ),
              )
            : _TemplateEditorPanel(
                template: selected,
                onTemplateChanged: (template) =>
                    ref.read(appControllerProvider.notifier).updateTemplate(template),
                onAddSubject: () => _addSubject(selected),
                onEditSubject: (subject) => _editSubject(selected, subject),
                onDeleteSubject: (subjectId) => _deleteSubject(selected, subjectId),
                onMoveSubjectUp: (index) => _moveSubject(selected, index, up: true),
                onMoveSubjectDown: (index) => _moveSubject(selected, index, up: false),
              );

        return Padding(
          padding: const EdgeInsets.all(16),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 380,
                      child: _PaneScrollView(child: listPanel),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _PaneScrollView(child: editorPanel),
                    ),
                  ],
                )
              : DefaultTabController(
                  length: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Templates'),
                          Tab(text: 'Editor'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: TabBarView(
                          children: [
                            SingleChildScrollView(child: listPanel),
                            SingleChildScrollView(child: editorPanel),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  SubjectTemplate? _resolveSelected(List<SubjectTemplate> templates) {
    if (templates.isEmpty) return null;
    _selectedTemplateId ??= templates.first.id;
    for (final t in templates) {
      if (t.id == _selectedTemplateId) return t;
    }
    _selectedTemplateId = templates.first.id;
    return templates.first;
  }

  Future<void> _createTemplate() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Template'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Template Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final template = SubjectTemplate(
      id: _uuid.v4(),
      name: name,
      builtIn: false,
      subjects: const [],
    );
    await ref.read(appControllerProvider.notifier).addTemplate(template);
    if (mounted) setState(() => _selectedTemplateId = template.id);
  }

  Future<void> _renameTemplate(SubjectTemplate template) async {
    final controller = TextEditingController(text: template.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Template'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Template Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    await ref
        .read(appControllerProvider.notifier)
        .updateTemplate(template.copyWith(name: name));
  }

  Future<void> _addSubject(SubjectTemplate template) async {
    final subject = await _showSubjectEditorDialog();
    if (subject == null) return;
    final next = template.copyWith(subjects: [...template.subjects, subject]);
    await ref.read(appControllerProvider.notifier).updateTemplate(next);
  }

  Future<void> _editSubject(SubjectTemplate template, TemplateSubject subject) async {
    final edited = await _showSubjectEditorDialog(initial: subject);
    if (edited == null) return;
    final next = template.copyWith(
      subjects: [
        for (final s in template.subjects) if (s.id == subject.id) edited else s,
      ],
    );
    await ref.read(appControllerProvider.notifier).updateTemplate(next);
  }

  Future<void> _deleteSubject(SubjectTemplate template, String subjectId) async {
    final next = template.copyWith(
      subjects: template.subjects.where((s) => s.id != subjectId).toList(),
    );
    await ref.read(appControllerProvider.notifier).updateTemplate(next);
  }

  Future<void> _moveSubject(SubjectTemplate template, int index, {required bool up}) async {
    final list = [...template.subjects];
    final target = up ? index - 1 : index + 1;
    if (target < 0 || target >= list.length) return;
    final item = list.removeAt(index);
    list.insert(target, item);
    await ref
        .read(appControllerProvider.notifier)
        .updateTemplate(template.copyWith(subjects: list));
  }

  Future<TemplateSubject?> _showSubjectEditorDialog({TemplateSubject? initial}) async {
    final title = TextEditingController(text: initial?.title ?? '');
    final ch = TextEditingController(text: '${initial?.creditHours ?? 3}');
    final tag = TextEditingController(text: initial?.tag ?? '');
    var includeInGpa = initial?.includeInGpa ?? true;

    return showDialog<TemplateSubject>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(initial == null ? 'Add Subject' : 'Edit Subject'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Course Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ch,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Credit Hours'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tag,
                  decoration: const InputDecoration(
                    labelText: 'Tag (Core / General / NC)',
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include in GPA'),
                  value: includeInGpa,
                  onChanged: (v) => setState(() => includeInGpa = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final parsedCh = int.tryParse(ch.text.trim());
                if (title.text.trim().isEmpty || parsedCh == null) return;
                Navigator.pop(
                  context,
                  TemplateSubject(
                    id: initial?.id ?? _uuid.v4(),
                    title: title.text.trim(),
                    creditHours: parsedCh,
                    includeInGpa: includeInGpa,
                    tag: tag.text.trim().isEmpty ? null : tag.text.trim(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateListPanel extends StatelessWidget {
  const _TemplateListPanel({
    required this.templates,
    required this.selectedTemplateId,
    required this.onSelect,
    required this.onAddTemplate,
    required this.onResetDefaults,
    required this.onLoadTemplate,
    required this.onAppendTemplate,
    required this.onDeleteTemplate,
    required this.onRenameTemplate,
  });

  final List<SubjectTemplate> templates;
  final String? selectedTemplateId;
  final ValueChanged<String> onSelect;
  final Future<void> Function() onAddTemplate;
  final Future<void> Function() onResetDefaults;
  final ValueChanged<String> onLoadTemplate;
  final ValueChanged<String> onAppendTemplate;
  final ValueChanged<String> onDeleteTemplate;
  final ValueChanged<SubjectTemplate> onRenameTemplate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: 'Subject Templates',
          subtitle: 'BS CS, BS English, and custom editable templates',
          trailing: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onResetDefaults,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset'),
              ),
              FilledButton.icon(
                onPressed: onAddTemplate,
                icon: const Icon(Icons.add),
                label: const Text('New'),
              ),
            ],
          ),
          child: Column(
            children: [
              for (final t in templates) ...[
                InkWell(
                  onTap: () => onSelect(t.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Ink(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: t.id == selectedTemplateId
                          ? const Color(0xFFEAF4F5)
                          : Colors.transparent,
                      border: Border.all(
                        color: t.id == selectedTemplateId
                            ? const Color(0xFFB9D8DC)
                            : const Color(0xFFE5ECEE),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                t.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (t.builtIn)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F6F7),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: const Color(0xFFD8E6E8)),
                                ),
                                child: const Text('Built-in'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('${t.subjects.length} subjects'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            OutlinedButton(
                              onPressed: () => onLoadTemplate(t.id),
                              child: const Text('Load'),
                            ),
                            OutlinedButton(
                              onPressed: () => onAppendTemplate(t.id),
                              child: const Text('Append'),
                            ),
                            IconButton(
                              tooltip: 'Rename',
                              onPressed: () => onRenameTemplate(t),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () => onDeleteTemplate(t.id),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TemplateEditorPanel extends StatelessWidget {
  const _TemplateEditorPanel({
    required this.template,
    required this.onTemplateChanged,
    required this.onAddSubject,
    required this.onEditSubject,
    required this.onDeleteSubject,
    required this.onMoveSubjectUp,
    required this.onMoveSubjectDown,
  });

  final SubjectTemplate template;
  final ValueChanged<SubjectTemplate> onTemplateChanged;
  final VoidCallback onAddSubject;
  final ValueChanged<TemplateSubject> onEditSubject;
  final ValueChanged<String> onDeleteSubject;
  final ValueChanged<int> onMoveSubjectUp;
  final ValueChanged<int> onMoveSubjectDown;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Template Editor',
      subtitle: template.name,
      trailing: FilledButton.icon(
        onPressed: onAddSubject,
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
      ),
      child: template.subjects.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: Text('No subjects yet. Add subjects to build the template.'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < template.subjects.length; i++) ...[
                  _SubjectRow(
                    index: i,
                    totalCount: template.subjects.length,
                    subject: template.subjects[i],
                    onEdit: () => onEditSubject(template.subjects[i]),
                    onDelete: () => onDeleteSubject(template.subjects[i].id),
                    onMoveUp: i == 0 ? null : () => onMoveSubjectUp(i),
                    onMoveDown: i == template.subjects.length - 1
                        ? null
                        : () => onMoveSubjectDown(i),
                    onToggleInclude: (value) => onTemplateChanged(
                      template.copyWith(
                        subjects: [
                          for (final s in template.subjects)
                            if (s.id == template.subjects[i].id)
                              s.copyWith(includeInGpa: value)
                            else
                              s,
                        ],
                      ),
                    ),
                  ),
                  if (i != template.subjects.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.index,
    required this.totalCount,
    required this.subject,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleInclude,
    this.onMoveUp,
    this.onMoveDown,
  });

  final int index;
  final int totalCount;
  final TemplateSubject subject;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleInclude;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  Widget build(BuildContext context) {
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
                  '${index + 1}. ${subject.title}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              IconButton(
                onPressed: onMoveUp,
                icon: const Icon(Icons.keyboard_arrow_up),
              ),
              IconButton(
                onPressed: onMoveDown,
                icon: const Icon(Icons.keyboard_arrow_down),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _Badge(label: 'CH', value: '${subject.creditHours}'),
              _Badge(label: 'Tag', value: subject.tag ?? '-'),
              _Badge(
                label: 'GPA',
                value: subject.includeInGpa ? 'Included' : 'Excluded',
                valueColor: subject.includeInGpa
                    ? Colors.green.shade700
                    : Colors.orange.shade700,
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Include in GPA'),
            value: subject.includeInGpa,
            onChanged: onToggleInclude,
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFDCE8EA)),
      ),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.black87),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: value,
              style: TextStyle(fontWeight: FontWeight.w800, color: valueColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaneScrollView extends StatefulWidget {
  const _PaneScrollView({required this.child});

  final Widget child;

  @override
  State<_PaneScrollView> createState() => _PaneScrollViewState();
}

class _PaneScrollViewState extends State<_PaneScrollView> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      interactive: true,
      child: SingleChildScrollView(
        controller: _controller,
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(right: 6),
          child: widget.child,
        ),
      ),
    );
  }
}
