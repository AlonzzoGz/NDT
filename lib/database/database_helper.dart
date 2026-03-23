import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sgt.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bodegas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        activa INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE productos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        fabricante TEXT,
        activo INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE traslados (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        folio TEXT NOT NULL,
        user_id INTEGER NOT NULL,
        estado TEXT NOT NULL DEFAULT 'ABIERTO',
        iniciado_en TEXT NOT NULL,
        finalizado_en TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE items_traslado (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        traslado_id INTEGER NOT NULL,
        producto_id INTEGER NOT NULL,
        bodega_id INTEGER NOT NULL,
        cantidad_valor INTEGER NOT NULL,
        cantidad_tipo TEXT NOT NULL DEFAULT 'UNIDAD',
        prioridad TEXT NOT NULL DEFAULT 'ESTANDAR',
        notas TEXT,
        FOREIGN KEY (traslado_id) REFERENCES traslados(id),
        FOREIGN KEY (producto_id) REFERENCES productos(id),
        FOREIGN KEY (bodega_id) REFERENCES bodegas(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE bitacora (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        accion TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await _seedData(db);
  }

  Future _seedData(Database db) async {
    await db.insert('users', {
      'name': 'Sucursal Apopa',
      'email': 'usuario_apopa@ndt.com',
      'password': 'pass123',
    });

    await db.insert('bodegas', {'nombre': 'Bodega Principal', 'activa': 1});
    await db.insert('bodegas', {'nombre': 'Bodega Secundaria', 'activa': 1});

    await db.insert('productos', {
      'nombre': 'Filtro de aire',
      'fabricante': 'Carrier',
      'activo': 1,
    });
    await db.insert('productos', {
      'nombre': 'Gas refrigerante R-410A',
      'fabricante': 'Dupont',
      'activo': 1,
    });
    await db.insert('productos', {
      'nombre': 'Control remoto universal',
      'fabricante': 'Genérico',
      'activo': 1,
    });
  }

  static String ahora() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
