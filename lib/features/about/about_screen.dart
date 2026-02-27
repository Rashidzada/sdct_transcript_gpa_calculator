import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../widgets/section_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version ?? AppConstants.appVersionFallback;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              SectionCard(
                title: AppConstants.appName,
                subtitle: 'Android + Windows offline transcript verification utility',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Line(label: 'Version', value: version),
                    const SizedBox(height: 8),
                    _Line(
                      label: 'Purpose',
                      value: 'Verification only, not official transcript',
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade100),
                      ),
                      child: Text(
                        AppConstants.unofficialDisclaimer,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.red.shade800,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Developer',
                subtitle: 'Offline-only app (no cloud, no auth, no online user data storage)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Line(
                      label: 'Developed by',
                      value: 'Rashid Zada (Software Engineer)',
                    ),
                    const SizedBox(height: 8),
                    const _Line(label: 'WhatsApp', value: '03470983567'),
                    const SizedBox(height: 8),
                    const _Line(label: 'Email', value: 'rashidzada6@gmail.com'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _launch(context, Uri.parse('https://wa.me/923470983567')),
                          icon: const Icon(Icons.chat_outlined),
                          label: const Text('Contact on WhatsApp'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _launch(
                            context,
                            Uri(
                              scheme: 'mailto',
                              path: 'rashidzada6@gmail.com',
                              queryParameters: {
                                'subject': 'SDCT Transcript GPA Calculator',
                              },
                            ),
                          ),
                          icon: const Icon(Icons.mail_outline),
                          label: const Text('Send Email'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Usage Notes',
                subtitle: 'Storage and sharing behavior',
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• Android: PDFs are saved in app-accessible storage folder.'),
                    SizedBox(height: 6),
                    Text('• Windows: App prompts for folder selection before saving PDF.'),
                    SizedBox(height: 6),
                    Text('• Share uses the system share sheet (e.g., WhatsApp).'),
                    SizedBox(height: 6),
                    Text('• Generated PDFs always include UNOFFICIAL watermark/disclaimer.'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _launch(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open: $uri')),
      );
    }
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black87),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}

