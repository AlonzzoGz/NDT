import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import 'database/database_helper.dart';
import 'models/session.dart';
import 'screens/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Cargar usuario automáticamente
  final db = await DatabaseHelper.instance.database;
  final users = await db.query('users', limit: 1);
  if (users.isNotEmpty) {
    Session.instance.login(
      id: users.first['id'] as int,
      name: users.first['name'] as String,
      email: users.first['email'] as String,
    );
  }

  runApp(const NdtApp());
}

class NdtApp extends StatelessWidget {
  const NdtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas de Traslado',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}
