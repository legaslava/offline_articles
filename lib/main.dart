import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/app_strings.dart';
import 'screens/articles_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // На десктопі sqflite працює через FFI.
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const OfflineArticlesApp());
}

class OfflineArticlesApp extends StatelessWidget {
  const OfflineArticlesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const ArticlesScreen(),
    );
  }
}
