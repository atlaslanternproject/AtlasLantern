
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/firebase/firebase_service.dart';
import 'app/app.dart';




Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FirebaseService.initialize();

  runApp(
    const ProviderScope(
      child: AtlasLanternApp(),
    ),
  );
}