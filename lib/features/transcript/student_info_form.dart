import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../models/student_info.dart';
import '../../widgets/section_card.dart';

class StudentInfoFormCard extends StatefulWidget {
  const StudentInfoFormCard({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final StudentInfo value;
  final ValueChanged<StudentInfo> onChanged;

  @override
  State<StudentInfoFormCard> createState() => _StudentInfoFormCardState();
}

class _StudentInfoFormCardState extends State<StudentInfoFormCard> {
  late final TextEditingController _name;
  late final TextEditingController _fatherName;
  late final TextEditingController _rollNo;
  late final TextEditingController _registrationNo;
  late final TextEditingController _program;
  late final TextEditingController _session;
  late final TextEditingController _semesterTitle;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.value.name);
    _fatherName = TextEditingController(text: widget.value.fatherName);
    _rollNo = TextEditingController(text: widget.value.rollNo);
    _registrationNo = TextEditingController(text: widget.value.registrationNo);
    _program = TextEditingController(text: widget.value.program);
    _session = TextEditingController(text: widget.value.session);
    _semesterTitle = TextEditingController(text: widget.value.semesterTitle);
  }

  @override
  void didUpdateWidget(covariant StudentInfoFormCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(_name, widget.value.name);
    _sync(_fatherName, widget.value.fatherName);
    _sync(_rollNo, widget.value.rollNo);
    _sync(_registrationNo, widget.value.registrationNo);
    _sync(_program, widget.value.program);
    _sync(_session, widget.value.session);
    _sync(_semesterTitle, widget.value.semesterTitle);
  }

  void _sync(TextEditingController controller, String next) {
    if (controller.text == next) return;
    controller.value = controller.value.copyWith(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
      composing: TextRange.empty,
    );
  }

  void _emit() {
    widget.onChanged(
      StudentInfo(
        name: _name.text,
        fatherName: _fatherName.text,
        rollNo: _rollNo.text,
        registrationNo: _registrationNo.text,
        program: _program.text,
        session: _session.text,
        semesterTitle: _semesterTitle.text,
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _fatherName.dispose();
    _rollNo.dispose();
    _registrationNo.dispose();
    _program.dispose();
    _session.dispose();
    _semesterTitle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final twoColumns = width > 700;

    final editableFields = [
      _FieldSpec('Name', _name),
      _FieldSpec('Father Name', _fatherName),
      _FieldSpec('Roll No', _rollNo),
      _FieldSpec('Registration No', _registrationNo),
      _FieldSpec('Program', _program),
      _FieldSpec('Session', _session),
      _FieldSpec('Semester Title', _semesterTitle),
    ];

    return SectionCard(
      title: 'Transcript Input',
      subtitle: 'Student info + fixed institution labels',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FixedLabelCard(
            label: 'University',
            value: AppConstants.universityName,
          ),
          const SizedBox(height: 8),
          _FixedLabelCard(
            label: 'Affiliated College',
            value: AppConstants.affiliatedCollege,
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              final fieldWidth = twoColumns
                  ? (maxWidth - 10) / 2
                  : maxWidth;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final field in editableFields)
                    SizedBox(
                      width: fieldWidth,
                      child: TextField(
                        controller: field.controller,
                        decoration: InputDecoration(labelText: field.label),
                        onChanged: (_) => _emit(),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FieldSpec {
  _FieldSpec(this.label, this.controller);
  final String label;
  final TextEditingController controller;
}

class _FixedLabelCard extends StatelessWidget {
  const _FixedLabelCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE8EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
