import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'services/vodu_api.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = VoduApi();
  runApp(VoduApp(api: api));
}

class VoduApp extends StatelessWidget {
  const VoduApp({super.key, required this.api});
  final VoduApi api;

  @override
  Widget build(BuildContext context) {
    final base = AppTheme.dark;
    return MaterialApp(
      title: 'VODU+',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.manropeTextTheme(base.textTheme),
      ),
      home: HomeScreen(api: api),
    );
  }
}