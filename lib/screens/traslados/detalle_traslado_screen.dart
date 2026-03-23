import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../database/sgt_dao.dart';
import '../../models/session.dart';
import '../../models/traslado.dart';
import '../../models/item_traslado.dart';
import '../../models/bodega.dart';
import '../../models/producto.dart';
import '../../models/bitacora.dart';
import 'pdf_screen.dart';

class DetalleTrasladoScreen extends StatefulWidget {
  final int trasladoId;
  const DetalleTrasladoScreen({super.key, required this.trasladoId});

  @override
  State<DetalleTrasladoScreen> createState() => _DetalleTrasladoScreenState();
}

class _DetalleTrasladoScreenState extends State<DetalleTrasladoScreen> {
  Traslado? _traslado;
  List<ItemTraslado> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _loading = true);
    final traslado = await SgtDao.instance.getTrasladoById(widget.trasladoId);
    final items = await SgtDao.instance.getItemsByTraslado(widget.trasladoId);
    if (!mounted) return;
    setState(() {
      _traslado = traslado;
      _items = items;
      _loading = false;
    });
  }

  Future<void> _agregarItem() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _AgregarItemSheet(trasladoId: widget.trasladoId),
    );
    _cargarDatos();
  }

  Future<void> _eliminarItem(int itemId, String nombre) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: const Text(
              'Eliminar ítem',
              style: TextStyle(color: Colors.white),
            ),
            content: Text(
              '¿Eliminar "$nombre" del traslado?',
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
    if (confirm == true) {
      await SgtDao.instance.deleteItem(itemId);
      await SgtDao.instance.insertBitacora(
        Bitacora(
          userId: Session.instance.userId!,
          accion: 'ELIMINAR_ITEM',
          descripcion: 'Se eliminó "$nombre" del traslado ${_traslado!.folio}',
          createdAt: DatabaseHelper.ahora(),
        ),
      );
      _cargarDatos();
    }
  }

  Future<void> _finalizarTraslado() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: const Text(
              'Finalizar traslado',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              '¿Finalizar este traslado? Se generará el PDF.',
              style: TextStyle(color: Color(0xFF94A3B8)),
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
                  'Finalizar',
                  style: TextStyle(color: Color(0xFF22C55E)),
                ),
              ),
            ],
          ),
    );
    if (confirm != true) return;

    final ahora = DatabaseHelper.ahora();
    final updated = Traslado(
      id: _traslado!.id,
      folio: _traslado!.folio,
      userId: _traslado!.userId,
      estado: 'ARCHIVADO',
      iniciadoEn: _traslado!.iniciadoEn,
      finalizadoEn: ahora,
    );
    await SgtDao.instance.updateTraslado(updated);
    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: 'FINALIZAR_TRASLADO',
        descripcion: 'Se finalizó el traslado ${_traslado!.folio}',
        createdAt: ahora,
      ),
    );
    await SgtDao.instance.limpiarTrasladosAntiguos();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => PdfScreen(trasladoId: widget.trasladoId),
      ),
      (route) => false,
    );
  }

  Future<void> _cancelarTraslado() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: const Text(
              'Cancelar traslado',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              '¿Cancelar este traslado? Esta acción no se puede deshacer.',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'Volver',
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Cancelar traslado',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ),
            ],
          ),
    );
    if (confirm != true) return;

    final ahora = DatabaseHelper.ahora();
    final updated = Traslado(
      id: _traslado!.id,
      folio: _traslado!.folio,
      userId: _traslado!.userId,
      estado: 'CANCELADO',
      iniciadoEn: _traslado!.iniciadoEn,
      finalizadoEn: ahora,
    );
    await SgtDao.instance.updateTraslado(updated);
    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: 'CANCELAR_TRASLADO',
        descripcion: 'Se canceló el traslado ${_traslado!.folio}',
        createdAt: ahora,
      ),
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final esAbierto = _traslado?.estado == 'ABIERTO';

    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _traslado?.folio ?? 'Traslado',
          style: const TextStyle(color: Colors.white),
        ),
        actions:
            esAbierto
                ? [
                  TextButton(
                    onPressed: _cancelarTraslado,
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ),
                  TextButton(
                    onPressed: _items.isEmpty ? null : _finalizarTraslado,
                    child: const Text(
                      'Finalizar',
                      style: TextStyle(color: Color(0xFF22C55E)),
                    ),
                  ),
                ]
                : null,
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    color: const Color(0xFF0F172A),
                    child: Row(
                      children: [
                        _estadoBadge(_traslado?.estado ?? ''),
                        const Spacer(),
                        Text(
                          '${_items.length} ítem(s)',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child:
                        _items.isEmpty
                            ? const Center(
                              child: Text(
                                'Sin ítems agregados',
                                style: TextStyle(color: Color(0xFF475569)),
                              ),
                            )
                            : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: _items.length,
                              itemBuilder: (_, i) => _itemCard(_items[i]),
                            ),
                  ),
                ],
              ),
      floatingActionButton:
          esAbierto
              ? FloatingActionButton(
                onPressed: _agregarItem,
                backgroundColor: const Color(0xFF3B82F6),
                child: const Icon(Icons.add, color: Colors.white),
              )
              : null,
    );
  }

  Widget _itemCard(ItemTraslado item) {
    final esUrgente = item.prioridad == 'URGENTE';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: esUrgente ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (esUrgente)
                      const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: Icon(
                          Icons.priority_high,
                          color: Color(0xFFEF4444),
                          size: 16,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        item.productoNombre ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.bodegaNombre ?? '',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                if (item.notas != null && item.notas!.isNotEmpty)
                  Text(
                    item.notas!,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${item.cantidadValor} ${item.cantidadTipo}',
            style: const TextStyle(
              color: Color(0xFF3B82F6),
              fontWeight: FontWeight.bold,
            ),
          ),
          if (_traslado?.estado == 'ABIERTO') ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Color(0xFF475569),
                size: 20,
              ),
              onPressed:
                  () => _eliminarItem(item.id!, item.productoNombre ?? ''),
            ),
          ],
        ],
      ),
    );
  }

  Widget _estadoBadge(String estado) {
    Color color;
    switch (estado) {
      case 'ABIERTO':
        color = const Color(0xFF22C55E);
        break;
      case 'ARCHIVADO':
        color = const Color(0xFF3B82F6);
        break;
      case 'CANCELADO':
        color = const Color(0xFFEF4444);
        break;
      default:
        color = const Color(0xFF94A3B8);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        estado,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _AgregarItemSheet extends StatefulWidget {
  final int trasladoId;
  const _AgregarItemSheet({required this.trasladoId});

  @override
  State<_AgregarItemSheet> createState() => _AgregarItemSheetState();
}

class _AgregarItemSheetState extends State<_AgregarItemSheet> {
  final _productoController = TextEditingController();
  final _fabricanteController = TextEditingController();
  final _cantidadController = TextEditingController(text: '1');
  final _notasController = TextEditingController();

  List<Producto> _sugerencias = [];
  List<Bodega> _bodegas = [];
  Bodega? _bodegaSeleccionada;
  Producto? _productoSeleccionado;
  String _cantidadTipo = 'UNIDAD';
  String _prioridad = 'ESTANDAR';
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargarBodegas();
  }

  Future<void> _cargarBodegas() async {
    final bodegas = await SgtDao.instance.getBodegas(soloActivas: true);
    if (!mounted) return;
    setState(() {
      _bodegas = bodegas;
      if (bodegas.isNotEmpty) _bodegaSeleccionada = bodegas.first;
    });
  }

  Future<void> _buscarProductos(String query) async {
    if (query.length < 2) {
      setState(() => _sugerencias = []);
      return;
    }
    final results = await SgtDao.instance.buscarProductos(query);
    if (!mounted) return;
    setState(() => _sugerencias = results);
  }

  Future<void> _guardar() async {
    if (_productoController.text.trim().isEmpty ||
        _bodegaSeleccionada == null ||
        _cantidadController.text.trim().isEmpty) {
      return;
    }

    setState(() => _guardando = true);

    int productoId;
    if (_productoSeleccionado != null) {
      productoId = _productoSeleccionado!.id!;
    } else {
      productoId = await SgtDao.instance.insertProducto(
        Producto(
          nombre: _productoController.text.trim(),
          fabricante:
              _fabricanteController.text.trim().isEmpty
                  ? null
                  : _fabricanteController.text.trim(),
        ),
      );
      await SgtDao.instance.insertBitacora(
        Bitacora(
          userId: Session.instance.userId!,
          accion: 'CREAR_PRODUCTO',
          descripcion:
              'Se creó el producto "${_productoController.text.trim()}" desde traslado',
          createdAt: DatabaseHelper.ahora(),
        ),
      );
    }

    final item = ItemTraslado(
      trasladoId: widget.trasladoId,
      productoId: productoId,
      bodegaId: _bodegaSeleccionada!.id!,
      cantidadValor: int.tryParse(_cantidadController.text) ?? 1,
      cantidadTipo: _cantidadTipo,
      prioridad: _prioridad,
      notas:
          _notasController.text.trim().isEmpty
              ? null
              : _notasController.text.trim(),
    );

    await SgtDao.instance.insertItem(item);
    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: 'AGREGAR_ITEM',
        descripcion:
            'Se agregó "${_productoController.text.trim()}" al traslado',
        createdAt: DatabaseHelper.ahora(),
      ),
    );

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Agregar ítem',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Producto con autocompletado
            TextField(
              controller: _productoController,
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Producto', Icons.inventory_2_outlined),
              onChanged: (v) {
                _productoSeleccionado = null;
                _buscarProductos(v);
              },
            ),
            if (_sugerencias.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children:
                      _sugerencias
                          .map(
                            (p) => ListTile(
                              dense: true,
                              title: Text(
                                p.nombre,
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle:
                                  p.fabricante != null
                                      ? Text(
                                        p.fabricante!,
                                        style: const TextStyle(
                                          color: Color(0xFF64748B),
                                        ),
                                      )
                                      : null,
                              onTap: () async {
                                setState(() {
                                  _productoSeleccionado = p;
                                  _productoController.text = p.nombre;
                                  _fabricanteController.text =
                                      p.fabricante ?? '';
                                  _sugerencias = [];
                                });
                                // Autorellenar última bodega usada
                                final ultimaBodegaId = await SgtDao.instance
                                    .getUltimaBodegaDeProducto(p.id!);
                                if (ultimaBodegaId != null && mounted) {
                                  final bodega = _bodegas.firstWhere(
                                    (b) => b.id == ultimaBodegaId,
                                    orElse: () => _bodegas.first,
                                  );
                                  setState(() => _bodegaSeleccionada = bodega);
                                }
                              },
                            ),
                          )
                          .toList(),
                ),
              ),
            const SizedBox(height: 12),

            // Fabricante
            TextField(
              controller: _fabricanteController,
              style: const TextStyle(color: Colors.white),
              decoration: _dec(
                'Fabricante (opcional)',
                Icons.business_outlined,
              ),
            ),
            const SizedBox(height: 12),

            // Bodega
            DropdownButtonFormField<Bodega>(
              value: _bodegaSeleccionada,
              dropdownColor: const Color(0xFF1E293B),
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Bodega', Icons.warehouse_outlined),
              items:
                  _bodegas
                      .map(
                        (b) =>
                            DropdownMenuItem(value: b, child: Text(b.nombre)),
                      )
                      .toList(),
              onChanged: (v) => setState(() => _bodegaSeleccionada = v),
            ),
            const SizedBox(height: 12),

            // Cantidad y tipo
            Row(
              children: [
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _cantidadController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: _dec('Cant.', Icons.numbers),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _cantidadTipo,
                    dropdownColor: const Color(0xFF1E293B),
                    style: const TextStyle(color: Colors.white),
                    decoration: _dec('Tipo', Icons.category_outlined),
                    items:
                        ['UNIDAD', 'CAJA', 'FARDO']
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => _cantidadTipo = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Prioridad
            DropdownButtonFormField<String>(
              value: _prioridad,
              dropdownColor: const Color(0xFF1E293B),
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Prioridad', Icons.flag_outlined),
              items: const [
                DropdownMenuItem(value: 'ESTANDAR', child: Text('Estándar')),
                DropdownMenuItem(value: 'URGENTE', child: Text('Urgente')),
              ],
              onChanged: (v) => setState(() => _prioridad = v!),
            ),
            const SizedBox(height: 12),

            // Notas
            TextField(
              controller: _notasController,
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Notas (opcional)', Icons.notes_outlined),
            ),
            const SizedBox(height: 20),

            // Botón guardar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child:
                    _guardando
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : const Text(
                          'Agregar ítem',
                          style: TextStyle(fontSize: 16),
                        ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
    prefixIcon: Icon(icon, color: const Color(0xFF94A3B8)),
    filled: true,
    fillColor: const Color(0xFF1E293B),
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
  );

  @override
  void dispose() {
    _productoController.dispose();
    _fabricanteController.dispose();
    _cantidadController.dispose();
    _notasController.dispose();
    super.dispose();
  }
}
