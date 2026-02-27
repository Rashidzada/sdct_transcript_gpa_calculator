import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/app_controller.dart';
import '../../widgets/section_card.dart';

class GradingScaleScreen extends ConsumerStatefulWidget {
  const GradingScaleScreen({super.key});

  @override
  ConsumerState<GradingScaleScreen> createState() => _GradingScaleScreenState();
}

class _GradingScaleScreenState extends ConsumerState<GradingScaleScreen> {
  final TextEditingController _scoreFilter = TextEditingController();
  String _scoreFilterText = '';

  @override
  void initState() {
    super.initState();
    _scoreFilter.addListener(() {
      setState(() => _scoreFilterText = _scoreFilter.text.trim());
    });
  }

  @override
  void dispose() {
    _scoreFilter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appStateAsync = ref.watch(appControllerProvider);
    return appStateAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (appState) {
        final rows = appState.gradingScale.where((row) {
          if (_scoreFilterText.isEmpty) return true;
          return '${row.score}'.contains(_scoreFilterText);
        }).toList();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                title: 'SDCT Grading Scale',
                subtitle: 'Editable advanced grading map (0-100), exact defaults loaded',
                trailing: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => ref
                          .read(appControllerProvider.notifier)
                          .resetGradingScale(),
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Reset to Default'),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Lock Scale'),
                        const SizedBox(width: 6),
                        Switch.adaptive(
                          value: appState.scaleLocked,
                          onChanged: (value) => ref
                              .read(appControllerProvider.notifier)
                              .toggleScaleLock(value),
                        ),
                      ],
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _InfoPill(
                          label: 'Rows',
                          value: '${appState.gradingScale.length}',
                        ),
                        const _InfoPill(
                          label: 'Special Exclusions',
                          value: 'I / W / P (Excluded)',
                        ),
                        _InfoPill(
                          label: 'Edit Status',
                          value: appState.scaleLocked ? 'Locked' : 'Unlocked',
                          valueColor: appState.scaleLocked
                              ? Colors.orange.shade700
                              : Colors.green.shade700,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _scoreFilter,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Filter by score (optional)',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FBFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFDCE8EA)),
                      ),
                      child: const Text(
                        'Special grade types: I (Incomplete), W (Withdraw), P (Pass) are excluded from GPA calculation. The editable table below applies to Normal courses only.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Card(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text('${row.score}'),
                        ),
                        title: Text('Score ${row.score}'),
                        subtitle: Text(_scoreLabel(row.score)),
                        trailing: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              'GP ${row.gradePoint.toStringAsFixed(1)}',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            IconButton(
                              onPressed: appState.scaleLocked
                                  ? null
                                  : () => _editRow(context, row.score, row.gradePoint),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                          ],
                        ),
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

  String _scoreLabel(int score) {
    if (score >= 85) return 'A range (85+)';
    if (score < 50) return 'F range (49 and below)';
    return 'Exact SDCT score mapping';
  }

  Future<void> _editRow(BuildContext context, int score, double currentGp) async {
    final controller = TextEditingController(text: currentGp.toStringAsFixed(1));
    final updated = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit score $score'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Grade Point'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());
              if (value == null) return;
              Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated == null) return;
    await ref
        .read(appControllerProvider.notifier)
        .updateGradingScaleValue(score, updated);
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

