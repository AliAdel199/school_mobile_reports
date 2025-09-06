import 'package:flutter/material.dart';
import 'package:school_mobile_reports/reports_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hvqpucjmtwqtaqydpskv.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imh2cXB1Y2ptdHdxdGFxeWRwc2t2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM1Mjg3NjEsImV4cCI6MjA2OTEwNDc2MX0.trWf50z1EiUij7cwDUooo6jVFCjVIm2ya1Pf2Pmvg5c',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'School Reports',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginPage(),
        '/reports': (_) => const ReportsPage(),
      },
    );
  }
}
