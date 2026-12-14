import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app/uas_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? startupError;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    startupError = e.toString();
  }

  runApp(UasApp(startupError: startupError));
}
