import 'package:flutter/material.dart';
import '../../database/sgt_dao.dart';
import '../../models/bodega.dart';
import '../../models/session.dart';
import '../../models/bitacora.dart';
import '../../database/database_helper.dart';

class BodegasScreen extends StatefulWidget {
  const BodegasScreen({super.key});

  @override
  State<BodegasScreen> createState() => _BodegasScreenState();
}

class _BodegasScreenState extends State<BodegasScreen> {
  List<Bodega> _bodegas = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final data = await SgtDao.instance.getBodegas();
    if (!mounted) return;
    setState(() {
      _bodegas = data;
      _loading = false;
    });
  }

  Future<void> _mostrarFormulario({Bodega? bodega}) async {
    final controller = TextEditingController(text: bodega?.nombre ?? '');
    await showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: Text(
              bodega == null ? 'Nueva bodega' : 'Editar bodega',
              style: const TextStyle(color: Colors.white),
            ),
            content: TextField(
              controller: controller,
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
                  final nombre = controller.text.trim();
                  if (nombre.isEmpty) return;
                  final ahora = DatabaseHelper.ahora();
                  if (bodega == null) {
                    await SgtDao.instance.insertBodega(Bodega(nombre: nombre));
                    await SgtDao.instance.insertBitacora(
                      Bitacora(
                        userId: Session.instance.userId!,
                        accion: 'CREAR_BODEGA',
                        descripcion: 'Se creó la bodega "$nombre"',
                        createdAt: ahora,
                      ),
                    );
                  } else {
                    await SgtDao.instance.updateBodega(
                      Bodega(
                        id: bodega.id,
                        nombre: nombre,
                        activa: bodega.activa,
                      ),
                    );
                    await SgtDao.instance.insertBitacora(
                      Bitacora(
                        userId: Session.instance.userId!,
                        accion: 'EDITAR_BODEGA',
                        descripcion: 'Se editó la bodega "$nombre"',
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

  Future<void> _toggleBodega(Bodega bodega) async {
    final nuevaActiva = !bodega.activa;
    await SgtDao.instance.toggleBodega(bodega.id!, nuevaActiva);
    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: nuevaActiva ? 'REACTIVAR_BODEGA' : 'DESACTIVAR_BODEGA',
        descripcion:
            'Se ${nuevaActiva ? 'reactivó' : 'desactivó'} la bodega "${bodega.nombre}"',
        createdAt: DatabaseHelper.ahora(),
      ),
    );
    _cargar();
  }

  Future<void> _eliminarBodega(Bodega bodega) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: const Text(
              'Eliminar bodega',
              style: TextStyle(color: Colors.white),
            ),
            content: Text(
              '¿Eliminar "${bodega.nombre}" permanentemente?',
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
    await SgtDao.instance.deleteBodega(bodega.id!);
    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: 'ELIMINAR_BODEGA',
        descripcion: 'Se eliminó la bodega "${bodega.nombre}"',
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
        title: const Text('Bodegas', style: TextStyle(color: Colors.white)),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _bodegas.isEmpty
              ? const Center(
                child: Text(
                  'Sin bodegas',
                  style: TextStyle(color: Color(0xFF475569)),
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _bodegas.length,
                itemBuilder: (_, i) {
                  final b = _bodegas[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.warehouse_outlined,
                        color:
                            b.activa
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFF475569),
                      ),
                      title: Text(
                        b.nombre,
                        style: TextStyle(
                          color:
                              b.activa ? Colors.white : const Color(0xFF475569),
                        ),
                      ),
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
                                  b.activa
                                      ? const Color(
                                        0xFF22C55E,
                                      ).withValues(alpha: 0.1)
                                      : const Color(
                                        0xFF475569,
                                      ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              b.activa ? 'Activa' : 'Inactiva',
                              style: TextStyle(
                                color:
                                    b.activa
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
                            onPressed: () => _mostrarFormulario(bodega: b),
                          ),
                          IconButton(
                            icon: Icon(
                              b.activa ? Icons.toggle_on : Icons.toggle_off,
                              color:
                                  b.activa
                                      ? const Color(0xFF22C55E)
                                      : const Color(0xFF475569),
                            ),
                            onPressed: () => _toggleBodega(b),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Color(0xFFEF4444),
                              size: 18,
                            ),
                            onPressed: () => _eliminarBodega(b),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        backgroundColor: const Color(0xFF3B82F6),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
