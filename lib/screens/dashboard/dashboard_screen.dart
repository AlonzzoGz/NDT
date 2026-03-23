import 'package:flutter/material.dart';
import '../../database/sgt_dao.dart';
import '../../models/session.dart';
import '../../models/traslado.dart';
import '../traslados/crear_traslado_screen.dart';
import '../traslados/detalle_traslado_screen.dart';
import '../traslados/historial_screen.dart';
import '../traslados/pdf_screen.dart';
import '../bodegas/bodegas_screen.dart';
import '../productos/productos_screen.dart';
import '../bitacora/bitacora_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Traslado? _trasladoAbierto;
  List<Traslado> _ultimosTraslados = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final abierto = await SgtDao.instance.getTrasladoAbierto();
    final ultimos = await SgtDao.instance.getUltimosTraslados();
    if (!mounted) return;
    setState(() {
      _trasladoAbierto = abierto;
      _ultimosTraslados = ultimos;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text(
          'Notas de Traslado',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, color: Colors.white),
            color: const Color(0xFF1E293B),
            onSelected: (value) {
              switch (value) {
                case 'historial':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistorialScreen()),
                  ).then((_) => _cargarDatos());
                  break;
                case 'bodegas':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BodegasScreen()),
                  );
                  break;
                case 'productos':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProductosScreen()),
                  );
                  break;
                case 'bitacora':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BitacoraScreen()),
                  );
                  break;
              }
            },
            itemBuilder:
                (_) => [
                  _menuItem('historial', Icons.history, 'Historial'),
                  _menuItem('bodegas', Icons.warehouse_outlined, 'Bodegas'),
                  _menuItem(
                    'productos',
                    Icons.inventory_2_outlined,
                    'Productos',
                  ),
                  _menuItem('bitacora', Icons.list_alt_outlined, 'Bitácora'),
                ],
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: _cargarDatos,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, ${Session.instance.userName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Panel de control',
                        style: TextStyle(color: Color(0xFF94A3B8)),
                      ),
                      const SizedBox(height: 24),
                      _buildTrasladoEnCurso(),
                      const SizedBox(height: 24),
                      const Text(
                        'Últimos traslados',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildUltimosTraslados(),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildTrasladoEnCurso() {
    if (_trasladoAbierto == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.swap_horiz_rounded,
              size: 48,
              color: Color(0xFF475569),
            ),
            const SizedBox(height: 12),
            const Text(
              'No hay traslado en curso',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CrearTrasladoScreen(),
                    ),
                  ).then((_) => _cargarDatos()),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo Traslado'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF22C55E),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Traslado en curso',
                style: TextStyle(color: Color(0xFF22C55E), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _trasladoAbierto!.folio,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Iniciado: ${_trasladoAbierto!.iniciadoEn}',
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => DetalleTrasladoScreen(
                            trasladoId: _trasladoAbierto!.id!,
                          ),
                    ),
                  ).then((_) => _cargarDatos()),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Ver traslado'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUltimosTraslados() {
    if (_ultimosTraslados.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'Sin traslados archivados',
            style: TextStyle(color: Color(0xFF475569)),
          ),
        ),
      );
    }

    return Column(
      children:
          _ultimosTraslados.map((t) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF3B82F6),
                ),
                title: Text(
                  t.folio,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  t.iniciadoEn,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.picture_as_pdf,
                    color: Color(0xFF3B82F6),
                  ),
                  tooltip: 'Ver PDF',
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PdfScreen(trasladoId: t.id!),
                        ),
                      ).then((_) => _cargarDatos()),
                ),
              ),
            );
          }).toList(),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF94A3B8), size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
