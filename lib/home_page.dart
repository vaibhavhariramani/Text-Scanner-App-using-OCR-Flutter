import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'about_page.dart';
import 'recognizer.dart';
import 'result_page.dart';
import 'scan_store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, required this.reader});

  final ScanStore store;
  final TextReader reader;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _picker = ImagePicker();
  List<Scan> _scans = [];
  String _query = '';
  ScanLanguage _language = ScanLanguage.latin;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
    _recoverLostPhoto();
  }

  Future<void> _reload() async {
    final scans = await widget.store.load();
    if (mounted) setState(() => _scans = scans);
  }

  /// Android can close the app while the camera is open. The photo it took is
  /// handed over on the next start.
  Future<void> _recoverLostPhoto() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final lost = await _picker.retrieveLostData();
    final file = lost.file;
    if (file != null) await _read(file);
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source);
      if (file != null) await _read(file);
    } on PlatformException {
      _say(source == ImageSource.camera
          ? 'The camera could not be opened.'
          : 'Your photos could not be opened.');
    }
  }

  Future<void> _read(XFile file) async {
    setState(() => _busy = true);
    String? text;
    try {
      text = await widget.reader.read(file.path, _language);
    } catch (_) {
      _say('This photo could not be read. Try another one.');
    } finally {
      // The picker hands over a private copy, which is no longer needed.
      try {
        await File(file.path).delete();
      } on FileSystemException {
        // Already gone.
      }
      if (mounted) setState(() => _busy = false);
    }
    if (text == null || !mounted) return;
    if (text.isEmpty) {
      _say('No text found. Try a sharper photo with more light.');
      return;
    }
    final now = DateTime.now();
    final scan =
        Scan(id: '${now.microsecondsSinceEpoch}', text: text, createdAt: now);
    await widget.store.save(scan);
    await _open(scan);
  }

  Future<void> _open(Scan scan) async {
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ResultPage(scan: scan, store: widget.store),
    ));
    await _reload();
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final shown =
        _scans.where((s) => s.text.toLowerCase().contains(query)).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Scanner'),
        actions: [
          IconButton(
            tooltip: 'About and privacy',
            icon: const Icon(Icons.info_outline),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => AboutPage(store: widget.store),
              ));
              await _reload();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _ScanCard(
              busy: _busy,
              language: _language,
              onLanguage: (l) => setState(() => _language = l),
              onCamera: () => _pick(ImageSource.camera),
              onGallery: () => _pick(ImageSource.gallery),
            ),
            const SizedBox(height: 24),
            if (_scans.isEmpty)
              const _EmptyState()
            else ...[
              Text('Recent scans',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search your scans',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              if (shown.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No scans match.', textAlign: TextAlign.center),
                ),
              for (final scan in shown)
                Dismissible(
                  key: ValueKey(scan.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) => _delete(scan),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: const Icon(Icons.description_outlined),
                    title: Text(scan.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(_when(context, scan.createdAt)),
                    onTap: () => _open(scan),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _delete(Scan scan) async {
    setState(() => _scans.removeWhere((s) => s.id == scan.id));
    await widget.store.delete(scan.id);
    _say('Scan deleted.');
  }

  static String _when(BuildContext context, DateTime t) {
    final l = MaterialLocalizations.of(context);
    return '${l.formatMediumDate(t)}, '
        '${l.formatTimeOfDay(TimeOfDay.fromDateTime(t))}';
  }
}

class _ScanCard extends StatelessWidget {
  const _ScanCard({
    required this.busy,
    required this.language,
    required this.onLanguage,
    required this.onCamera,
    required this.onGallery,
  });

  final bool busy;
  final ScanLanguage language;
  final ValueChanged<ScanLanguage> onLanguage;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Copy text from any photo',
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Works offline. Your photos stay on this phone.'),
            const SizedBox(height: 16),
            DropdownMenu<ScanLanguage>(
              initialSelection: language,
              expandedInsets: EdgeInsets.zero,
              label: const Text('Text language'),
              requestFocusOnTap: false,
              onSelected: (l) => l == null ? null : onLanguage(l),
              dropdownMenuEntries: [
                for (final l in ScanLanguage.values)
                  DropdownMenuEntry(value: l, label: l.label),
              ],
            ),
            const SizedBox(height: 16),
            if (busy)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              FilledButton.icon(
                onPressed: onCamera,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Take a photo'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: onGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose a photo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.document_scanner_outlined,
                size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            const Text('Your scans will appear here.'),
          ],
        ),
      );
}
