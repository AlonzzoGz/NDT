import 'package:flutter/material.dart';
import '../../database/sgt_dao.dart';
import '../../models/producto.dart';
import '../../models/session.dart';
import '../../models/bitacora.dart';
import '../../database/database_helper.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  List<Producto> _productos = [];
  List<Producto> _filtrados = [];
  final _buscarController = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final data = await SgtDao.instance.getProductos();
    if (!mounted) return;
    setState(() {
      _productos = data;
      _filtrados = data;
      _loading = false;
    });
  }

  void _filtrar(String query) {
    setState(() {
      _filtrados =
          _productos
              .where(
                (p) =>
                    p.nombre.toLowerCase().contains(query.toLowerCase()) ||
                    (p.fabricante?.toLowerCase().contains(
                          query.toLowerCase(),
                        ) ??
                        false),
              )
              .toList();
    });
  }

  Future<void> _mostrarFormulario({Producto? producto}) async {
    final nombreCtrl = TextEditingController(text: producto?.nombre ?? '');
    final fabricanteCtrl = TextEditingController(
      text: producto?.fabricante ?? '',
    );
    await showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: Text(
              producto == null ? 'Nuevo producto' : 'Editar producto',
              style: const TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF334155)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF3B82F6)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fabricanteCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Fabricante (opcional)',
                    labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF334155)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF3B82F6)),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final nombre = nombreCtrl.text.trim();
                  if (nombre.isEmpty) return;
                  final fabricante = fabricanteCtrl.text.trim();
                  final ahora = DatabaseHelper.ahora();
                  if (producto == null) {
                    await SgtDao.instance.insertProducto(
                      Producto(
                        nombre: nombre,
                        fabricante: fabricante.isEmpty ? null : fabricante,
                      ),
                    );
                    await SgtDao.instance.insertBitacora(
                      Bitacora(
                        userId: Session.instance.userId!,
                        accion: 'CREAR_PRODUCTO',
                        descripcion: 'Se creó el producto "$nombre"',
                        createdAt: ahora,
                      ),
                    );
                  } else {
                    await SgtDao.instance.updateProducto(
                      Producto(
                        id: producto.id,
                        nombre: nombre,
                        fabricante: fabricante.isEmpty ? null : fabricante,
                        activo: producto.activo,
                      ),
                    );
                    await SgtDao.instance.insertBitacora(
                      Bitacora(
                        userId: Session.instance.userId!,
                        accion: 'EDITAR_PRODUCTO',
                        descripcion: 'Se editó el producto "$nombre"',
                        createdAt: ahora,
                      ),
                    );
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _cargar();
                },
                child: const Text(
                  'Guardar',
                  style: TextStyle(color: Color(0xFF3B82F6)),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _toggleProducto(Producto producto) async {
    final nuevoActivo = !producto.activo;
    await SgtDao.instance.toggleProducto(producto.id!, nuevoActivo);
    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: nuevoActivo ? 'REACTIVAR_PRODUCTO' : 'DESACTIVAR_PRODUCTO',
        descripcion:
            'Se ${nuevoActivo ? 'reactivó' : 'desactivó'} el producto "${producto.nombre}"',
        createdAt: DatabaseHelper.ahora(),
      ),
    );
    _cargar();
  }

  Future<void> _eliminarProducto(Producto producto) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: const Text(
              'Eliminar producto',
              style: TextStyle(color: Colors.white),
            ),
            content: Text(
              '¿Eliminar "${producto.nombre}" permanentemente?',
              style: const TextStyle(color: Color(0xFF94A3B8)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Eliminar',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ),
            ],
          ),
    );
    if (confirm != true) return;
    await SgtDao.instance.deleteProducto(producto.id!);
    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: 'ELIMINAR_PRODUCTO',
        descripcion: 'Se eliminó el producto "${producto.nombre}"',
        createdAt: DatabaseHelper.ahora(),
      ),
    );
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Productos', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _buscarController,
              style: const TextStyle(color: Colors.white),
              onChanged: _filtrar,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o fabricante...',
                hintStyle: const TextStyle(color: Color(0xFF475569)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF334155)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF334155)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                ),
              ),
            ),
          ),
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _filtrados.isEmpty
                    ? const Center(
                      child: Text(
                        'Sin productos',
                        style: TextStyle(color: Color(0xFF475569)),
                      ),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _filtrados.length,
                      itemBuilder: (_, i) {
                        final p = _filtrados[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            leading: Icon(
                              Icons.inventory_2_outlined,
                              color:
                                  p.activo
                                      ? const Color(0xFF3B82F6)
                                      : const Color(0xFF475569),
                            ),
                            title: Text(
                              p.nombre,
                              style: TextStyle(
                                color:
                                    p.activo
                                        ? Colors.white
                                        : const Color(0xFF475569),
                              ),
                            ),
                            subtitle:
                                p.fabricante != null
                                    ? Text(
                                      p.fabricante!,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 12,
                                      ),
                                    )
                                    : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        p.activo
                                            ? const Color(
                                              0xFF22C55E,
                                            ).withValues(alpha: 0.1)
                                            : const Color(
                                              0xFF475569,
                                            ).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    p.activo ? 'Activo' : 'Inactivo',
                                    style: TextStyle(
                                      color:
                                          p.activo
                                              ? const Color(0xFF22C55E)
                                              : const Color(0xFF475569),
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Color(0xFF94A3B8),
                                    size: 18,
                                  ),
                                  onPressed:
                                      () => _mostrarFormulario(producto: p),
                                ),
                                IconButton(
                                  icon: Icon(
                                    p.activo
                                        ? Icons.toggle_on
                                        : Icons.toggle_off,
                                    color:
                                        p.activo
                                            ? const Color(0xFF22C55E)
                                            : const Color(0xFF475569),
                                  ),
                                  onPressed: () => _toggleProducto(p),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFEF4444),
                                    size: 18,
                                  ),
                                  onPressed: () => _eliminarProducto(p),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        backgroundColor: const Color(0xFF3B82F6),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  @override
  void dispose() {
    _buscarController.dispose();
    super.dispose();
  }
}
