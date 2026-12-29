import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Scan {
  const Scan({required this.id, required this.text, required this.createdAt});

  final String id;
  final String text;
  final DateTime createdAt;

  /// First non-empty line, used as the title in the list.
  String get title => text
      .split('\n')
      .map((l) => l.trim())
      .firstWhere((l) => l.isNotEmpty, orElse: () => 'Empty scan');

  Map<String, dynamic> toJson() =>
      {'id': id, 'text': text, 'createdAt': createdAt.toIso8601String()};

  factory Scan.fromJson(Map<String, dynamic> json) => Scan(
        id: json['id'] as String,
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Saved scans, newest first. Only the text is kept, only on this device.
class ScanStore {
  static const _key = 'scans';
  final _prefs = SharedPreferencesAsync();

  Future<List<Scan>> load() async {
    final raw = await _prefs.getStringList(_key) ?? const [];
    return [
      for (final entry in raw)
        Scan.fromJson(jsonDecode(entry) as Map<String, dynamic>),
    ];
  }

  Future<void> save(Scan scan) async {
    final scans = await load();
    final index = scans.indexWhere((s) => s.id == scan.id);
    if (index >= 0) {
      scans[index] = scan;
    } else {
      scans.insert(0, scan);
    }
    await _write(scans);
  }

  Future<void> delete(String id) async =>
      _write((await load()).where((s) => s.id != id).toList());

  Future<void> clear() => _prefs.remove(_key);

  Future<void> _write(List<Scan> scans) =>
      _prefs.setStringList(_key, [for (final s in scans) jsonEncode(s)]);
}
