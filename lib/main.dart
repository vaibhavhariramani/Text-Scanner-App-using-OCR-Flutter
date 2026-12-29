import 'package:flutter/material.dart';

import 'home_page.dart';
import 'recognizer.dart';
import 'scan_store.dart';

void main() => runApp(TextScannerApp(store: ScanStore(), reader: MlKitReader()));

class TextScannerApp extends StatelessWidget {
  const TextScannerApp({super.key, required this.store, required this.reader});

  final ScanStore store;
  final TextReader reader;

  ThemeData _theme(Brightness brightness) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2F5BEA),
          brightness: brightness,
        ),
      );

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Text Scanner',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: HomePage(store: store, reader: reader),
      );
}
