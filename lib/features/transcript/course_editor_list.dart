import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/course_entry.dart';
import '../../services/gpa_calculator_service.dart';
import '../../widgets/section_card.dart';

class CourseEditorListCard extends StatelessWidget {
  const CourseEditorListCard({
    super.key,
    required this.courses,
    required this.evaluationByCourseId,
    required this.onAddCourse,
    required this.onCourseChanged,
    required this.onRemoveCourse,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final List<CourseEntry> courses;
  final Map<String, CourseEvaluation> evaluationByCourseId;
  final VoidCallback onAddCourse;
  final ValueChanged<CourseEntry> onCourseChanged;
  final ValueChanged<String> onRemoveCourse;
  final ValueChanged<int> onMoveUp;
  final ValueChanged<int> onMoveDown;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Courses',
      subtitle: 'Marks, CH, grade type, GPA inclusion and row auto-calculation',
      trailing: FilledButton.icon(
        onPressed: onAddCourse,
        icon: const Icon(Icons.add),
        label: const Text('Add Course'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < courses.length; i++) ...[
            _CourseEditorCard(
              key: ValueKey(courses[i].id),
              index: i,
              totalCount: courses.length,
              value: courses[i],
              evaluation: evaluationByCourseId[courses[i].id],
              onChanged: onCourseChanged,
              onRemove: () => onRemoveCourse(courses[i].id),
              onMoveUp: i == 0 ? null : () => onMoveUp(i),
              onMoveDown: i == courses.length - 1 ? null : () => onMoveDown(i),
            ),
            if (i != courses.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _CourseEditorCard extends StatefulWidget {
  const _CourseEditorCard({
    super.key,
    required this.index,
    required this.totalCount,
    required this.value,
    required this.onChanged,
    required this.onRemove,
    this.onMoveUp,
    this.onMoveDown,
    this.evaluation,
  });

  final int index;
  final int totalCount;
  final CourseEntry value;
  final ValueChanged<CourseEntry> onChanged;
  final VoidCallback onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final CourseEvaluation? evaluation;

  @override
  State<_CourseEditorCard> createState() => _CourseEditorCardState();
}

class _CourseEditorCardState extends State<_CourseEditorCard> {
  late final TextEditingController _title;
  late final TextEditingController _creditHours;
  late final TextEditingController _marks;
  late final TextEditingController _tag;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.value.title);
    _creditHours = TextEditingController(text: '${widget.value.creditHours}');
    _marks = TextEditingController(text: widget.value.marks?.toString() ?? '');
    _tag = TextEditingController(text: widget.value.tag ?? '');
  }

  @override
  void didUpdateWidget(covariant _CourseEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(_title, widget.value.title);
    _sync(_creditHours, '${widget.value.creditHours}');
    _sync(_marks, widget.value.marks?.toString() ?? '');
    _sync(_tag, widget.value.tag ?? '');
  }

  void _sync(TextEditingController c, String next) {
    if (c.text == next) return;
    c.value = c.value.copyWith(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
      composing: TextRange.empty,
    );
  }

  void _emit({
    String? title,
    int? creditHours,
    int? marks,
    bool clearMarks = false,
    CourseGradeType? gradeType,
    bool? ignoreInGpa,
    String? tag,
    bool clearTag = false,
  }) {
    widget.onChanged(
      widget.value.copyWith(
        title: title,
        creditHours: creditHours,
        marks: marks,
        clearMarks: clearMarks,
        gradeType: gradeType,
        ignoreInGpa: ignoreInGpa,
        tag: tag,
        clearTag: clearTag,
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _creditHours.dispose();
    _marks.dispose();
    _tag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eval = widget.evaluation;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E8EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Course ${widget.index + 1}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              IconButton(
                onPressed: widget.onMoveUp,
                tooltip: 'Move up',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.keyboard_arrow_up),
              ),
              IconButton(
                onPressed: widget.onMoveDown,
                tooltip: 'Move down',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.keyboard_arrow_down),
              ),
              IconButton(
                onPressed: widget.onRemove,
                tooltip: 'Delete course',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Course Title'),
            onChanged: (v) => _emit(title: v),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              final compact = maxWidth < 420;
              final smallField = compact ? maxWidth : (maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: compact ? (maxWidth - 8) / 2 : 120,
                    child: TextField(
                      controller: _creditHours,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'CH'),
                      onChanged: (v) {
                        final parsed = int.tryParse(v);
                        if (parsed != null) _emit(creditHours: parsed);
                      },
                    ),
                  ),
                  SizedBox(
                    width: compact ? (maxWidth - 8) / 2 : 140,
                    child: TextField(
                      controller: _marks,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Marks %'),
                      onChanged: (v) {
                        if (v.trim().isEmpty) {
                          _emit(clearMarks: true);
                          return;
                        }
                        final parsed = int.tryParse(v);
                        if (parsed != null) _emit(marks: parsed);
                      },
                    ),
                  ),
                  SizedBox(
                    width: smallField,
                    child: DropdownButtonFormField<CourseGradeType>(
                      initialValue: widget.value.gradeType,
                      decoration: const InputDecoration(labelText: 'Grade Type'),
                      items: CourseGradeType.values
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e == CourseGradeType.normal ? 'Normal' : e.label,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        _emit(gradeType: value);
                      },
                    ),
                  ),
                  SizedBox(
                    width: smallField,
                    child: TextField(
                      controller: _tag,
                      decoration: const InputDecoration(labelText: 'Tag (optional)'),
                      onChanged: (v) => _emit(tag: v, clearTag: v.trim().isEmpty),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            value: widget.value.ignoreInGpa,
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Ignore in GPA (NC)'),
            subtitle: const Text('Excluded from GPA numerator and denominator'),
            onChanged: (v) => _emit(ignoreInGpa: v),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetricChip(
                label: 'Grade',
                value: eval?.letterGrade ?? '-',
              ),
              _MetricChip(
                label: 'GP',
                value: eval?.gradePoint?.toStringAsFixed(1) ?? '-',
              ),
              _MetricChip(
                label: 'GPxCH',
                value: eval?.gpxCh?.toStringAsFixed(2) ?? '-',
              ),
              _MetricChip(
                label: 'GPA Inclusion',
                value: (eval?.includedInGpa ?? false) ? 'Included' : 'Excluded',
                valueColor: (eval?.includedInGpa ?? false)
                    ? Colors.green.shade700
                    : Colors.orange.shade700,
              ),
              if ((eval?.exclusionReason ?? '').isNotEmpty)
                _MetricChip(
                  label: 'Reason',
                  value: eval!.exclusionReason!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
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
              style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
