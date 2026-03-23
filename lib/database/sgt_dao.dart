import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/user.dart';
import '../models/bodega.dart';
import '../models/producto.dart';
import '../models/traslado.dart';
import '../models/item_traslado.dart';
import '../models/bitacora.dart';

class SgtDao {
  static final SgtDao instance = SgtDao._init();
  SgtDao._init();

  Future<Database> get _db async => await DatabaseHelper.instance.database;

  // ─── USUARIOS ───────────────────────────────────────────────
  Future<User?> login(String email, String password) async {
    final db = await _db;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  // ─── BODEGAS ────────────────────────────────────────────────
  Future<List<Bodega>> getBodegas({bool soloActivas = false}) async {
    final db = await _db;
    final result =
        soloActivas
            ? await db.query('bodegas', where: 'activa = 1', orderBy: 'nombre')
            : await db.query('bodegas', orderBy: 'nombre');
    return result.map((e) => Bodega.fromMap(e)).toList();
  }

  Future<int> insertBodega(Bodega bodega) async {
    final db = await _db;
    return await db.insert('bodegas', bodega.toMap()..remove('id'));
  }

  Future<int> updateBodega(Bodega bodega) async {
    final db = await _db;
    return await db.update(
      'bodegas',
      bodega.toMap(),
      where: 'id = ?',
      whereArgs: [bodega.id],
    );
  }

  Future<int> toggleBodega(int id, bool activa) async {
    final db = await _db;
    return await db.update(
      'bodegas',
      {'activa': activa ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteBodega(int id) async {
    final db = await _db;
    return await db.delete('bodegas', where: 'id = ?', whereArgs: [id]);
  }

  // ─── PRODUCTOS ──────────────────────────────────────────────
  Future<List<Producto>> getProductos({bool soloActivos = false}) async {
    final db = await _db;
    final result =
        soloActivos
            ? await db.query(
              'productos',
              where: 'activo = 1',
              orderBy: 'nombre',
            )
            : await db.query('productos', orderBy: 'nombre');
    return result.map((e) => Producto.fromMap(e)).toList();
  }

  Future<List<Producto>> buscarProductos(String query) async {
    final db = await _db;
    final result = await db.query(
      'productos',
      where: 'activo = 1 AND (nombre LIKE ? OR fabricante LIKE ?)',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'nombre',
    );
    return result.map((e) => Producto.fromMap(e)).toList();
  }

  Future<int?> getUltimaBodegaDeProducto(int productoId) async {
    final db = await _db;
    final result = await db.rawQuery(
      '''
      SELECT bodega_id FROM items_traslado
      WHERE producto_id = ?
      ORDER BY id DESC
      LIMIT 1
    ''',
      [productoId],
    );
    if (result.isEmpty) return null;
    return result.first['bodega_id'] as int?;
  }

  Future<int> insertProducto(Producto producto) async {
    final db = await _db;
    return await db.insert('productos', producto.toMap()..remove('id'));
  }

  Future<int> updateProducto(Producto producto) async {
    final db = await _db;
    return await db.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> toggleProducto(int id, bool activo) async {
    final db = await _db;
    return await db.update(
      'productos',
      {'activo': activo ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProducto(int id) async {
    final db = await _db;
    return await db.delete('productos', where: 'id = ?', whereArgs: [id]);
  }

  // ─── TRASLADOS ──────────────────────────────────────────────
  Future<Traslado?> getTrasladoAbierto() async {
    final db = await _db;
    final result = await db.query(
      'traslados',
      where: 'estado = ?',
      whereArgs: ['ABIERTO'],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Traslado.fromMap(result.first);
  }

  Future<List<Traslado>> getUltimosTraslados() async {
    final db = await _db;
    final result = await db.query(
      'traslados',
      where: 'estado = ?',
      whereArgs: ['ARCHIVADO'],
      orderBy: 'id DESC',
      limit: 10,
    );
    return result.map((e) => Traslado.fromMap(e)).toList();
  }

  Future<List<Traslado>> getTodosTraslados() async {
    final db = await _db;
    final result = await db.query(
      'traslados',
      where: 'estado != ?',
      whereArgs: ['CANCELADO'],
      orderBy: 'id DESC',
    );
    return result.map((e) => Traslado.fromMap(e)).toList();
  }

  Future<Traslado?> getTrasladoById(int id) async {
    final db = await _db;
    final result = await db.query(
      'traslados',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return Traslado.fromMap(result.first);
  }

  Future<int> insertTraslado(Traslado traslado) async {
    final db = await _db;
    return await db.insert('traslados', traslado.toMap()..remove('id'));
  }

  Future<int> updateTraslado(Traslado traslado) async {
    final db = await _db;
    return await db.update(
      'traslados',
      traslado.toMap(),
      where: 'id = ?',
      whereArgs: [traslado.id],
    );
  }

  Future<String> generarFolio() async {
    final db = await _db;
    final year = DateTime.now().year;
    final result = await db.rawQuery('SELECT MAX(id) as maxId FROM traslados');
    final maxId = (result.first['maxId'] as int? ?? 0) + 1;
    return 'TRX-$year-${maxId.toString().padLeft(4, '0')}';
  }

  Future<void> limpiarTrasladosAntiguos() async {
    final db = await _db;
    final result = await db.query(
      'traslados',
      where: 'estado = ?',
      whereArgs: ['ARCHIVADO'],
      orderBy: 'id DESC',
    );
    if (result.length > 10) {
      final idsAEliminar = result.skip(10).map((e) => e['id']).toList();
      for (final id in idsAEliminar) {
        await db.delete(
          'items_traslado',
          where: 'traslado_id = ?',
          whereArgs: [id],
        );
        await db.delete('traslados', where: 'id = ?', whereArgs: [id]);
      }
    }
  }

  // ─── ITEMS ──────────────────────────────────────────────────
  Future<List<ItemTraslado>> getItemsByTraslado(int trasladoId) async {
    final db = await _db;
    final result = await db.rawQuery(
      '''
      SELECT
        it.*,
        p.nombre AS producto_nombre,
        p.fabricante,
        b.nombre AS bodega_nombre
      FROM items_traslado it
      JOIN productos p ON it.producto_id = p.id
      JOIN bodegas b ON it.bodega_id = b.id
      WHERE it.traslado_id = ?
      ORDER BY it.prioridad DESC, p.nombre
    ''',
      [trasladoId],
    );
    return result.map((e) => ItemTraslado.fromMap(e)).toList();
  }

  Future<int> insertItem(ItemTraslado item) async {
    final db = await _db;
    final existing = await db.query(
      'items_traslado',
      where: 'traslado_id = ? AND producto_id = ? AND bodega_id = ?',
      whereArgs: [item.trasladoId, item.productoId, item.bodegaId],
    );
    if (existing.isNotEmpty) {
      final existingItem = existing.first;
      final nuevaCantidad =
          (existingItem['cantidad_valor'] as int) + item.cantidadValor;
      return await db.update(
        'items_traslado',
        {'cantidad_valor': nuevaCantidad},
        where: 'id = ?',
        whereArgs: [existingItem['id']],
      );
    }
    return await db.insert('items_traslado', item.toMap()..remove('id'));
  }

  Future<int> deleteItem(int id) async {
    final db = await _db;
    return await db.delete('items_traslado', where: 'id = ?', whereArgs: [id]);
  }

  // ─── BITÁCORA ───────────────────────────────────────────────
  Future<List<Bitacora>> getBitacora() async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT b.*, u.name AS user_name
      FROM bitacora b
      JOIN users u ON b.user_id = u.id
      ORDER BY b.id DESC
      LIMIT 100
    ''');
    return result.map((e) => Bitacora.fromMap(e)).toList();
  }

  Future<int> insertBitacora(Bitacora bitacora) async {
    final db = await _db;
    return await db.insert('bitacora', bitacora.toMap()..remove('id'));
  }
}
