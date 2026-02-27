import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/about/about_screen.dart';
import 'features/grading_scale/grading_scale_screen.dart';
import 'features/history/history_screen.dart';
import 'features/templates/templates_screen.dart';
import 'features/transcript/transcript_screen.dart';
import 'services/app_controller.dart';
import 'widgets/live_clock_chip.dart';

class SdctTranscriptApp extends StatelessWidget {
  const SdctTranscriptApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const _AppRoot(),
    );
  }
}

class _AppRoot extends ConsumerWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appStateAsync = ref.watch(appControllerProvider);
    return appStateAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 42, color: Colors.red),
                const SizedBox(height: 12),
                const Text(
                  'Failed to initialize local data',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('$error'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(appControllerProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (_) => const _ShellScaffold(),
    );
  }
}

enum _AppSection {
  transcript('Transcript', Icons.description_outlined),
  templates('Templates', Icons.library_books_outlined),
  grading('Grading Scale', Icons.tune_outlined),
  history('History', Icons.history_outlined),
  about('About', Icons.info_outline);

  const _AppSection(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _ShellScaffold extends StatefulWidget {
  const _ShellScaffold();

  @override
  State<_ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends State<_ShellScaffold> {
  int _index = 0;

  final _pages = const [
    TranscriptScreen(),
    TemplatesScreen(),
    GradingScaleScreen(),
    HistoryScreen(),
    AboutScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;
    final showClock = width >= 360;
    final compactClock = width < 620;
    final subtitle = width < 500 ? 'UNOFFICIAL' : AppConstants.disclaimerShort;
    final title = _AppSection.values[_index].label;

    final body = isWide
        ? Row(
            children: [
              NavigationRail(
                extended: width >= 1220,
                selectedIndex: _index,
                onDestinationSelected: (value) => setState(() => _index = value),
                destinations: [
                  for (final section in _AppSection.values)
                    NavigationRailDestination(
                      icon: Icon(section.icon),
                      label: Text(section.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: _pages[_index]),
            ],
          )
        : _pages[_index];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          if (showClock)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: LiveClockChip(compact: compactClock),
              ),
            ),
        ],
      ),
      body: body,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: [
                for (final section in _AppSection.values)
                  NavigationDestination(
                    icon: Icon(section.icon),
                    label: section.label,
                  ),
              ],
            ),
    );
  }
}
