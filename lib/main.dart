import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:h2ko_game/core/config/supabase_config.dart';
import 'package:h2ko_game/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await SupabaseConfig.initialize();

  runApp(const H2KOApp());
}
