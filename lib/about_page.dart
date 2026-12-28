import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'scan_store.dart';

const privacyPolicyUrl =
    'https://github.com/vaibhavhariramani/Text-Scanner-App-using-OCR-Flutter/blob/main/PRIVACY.md';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.store});

  final ScanStore store;

  Future<void> _deleteAll(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete all scans?'),
        content: const Text('This removes every saved scan from this phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await store.clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('All scans deleted.')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About and privacy')),
        body: ListView(
          children: [
            const ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Everything stays on this phone'),
              subtitle: Text(
                'Photos are read on the device and then discarded. The app has '
                'no internet access, no account and no ads. Only the text you '
                'scan is saved, until you delete it.',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.policy_outlined),
              title: const Text('Privacy policy'),
              onTap: () => launchUrl(Uri.parse(privacyPolicyUrl),
                  mode: LaunchMode.externalApplication),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete all scans'),
              onTap: () => _deleteAll(context),
            ),
            ListTile(
              leading: const Icon(Icons.article_outlined),
              title: const Text('Open source licences'),
              onTap: () =>
                  showLicensePage(context: context, applicationName: 'Text Scanner'),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Made by Vaibhav Hariramani and Kshitij Murabatte.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
}
