import 'package:flutter/material.dart';
import '../../database/sgt_dao.dart';
import '../../models/traslado.dart';
import 'detalle_traslado_screen.dart';
import 'pdf_screen.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  List<Traslado> _traslados = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    final data = await SgtDao.instance.getTodosTraslados();
    if (!mounted) return;
    setState(() {
      _traslados = data;
      _loading = false;
    });
  }

  Color _estadoColor(String estado) {
    switch (estado) {
      case 'ABIERTO':
        return const Color(0xFF22C55E);
      case 'ARCHIVADO':
        return const Color(0xFF3B82F6);
      case 'CANCELADO':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Historial', style: TextStyle(color: Colors.white)),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _traslados.isEmpty
              ? const Center(
                child: Text(
                  'Sin traslados',
                  style: TextStyle(color: Color(0xFF475569)),
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _traslados.length,
                itemBuilder: (_, i) {
                  final t = _traslados[i];
                  final color = _estadoColor(t.estado);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.description_outlined, color: color),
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
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          t.estado,
                          style: TextStyle(color: color, fontSize: 11),
                        ),
                      ),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) =>
                                      t.estado == 'ARCHIVADO'
                                          ? PdfScreen(trasladoId: t.id!)
                                          : DetalleTrasladoScreen(
                                            trasladoId: t.id!,
                                          ),
                            ),
                          ).then((_) => _cargar()),
                    ),
                  );
                },
              ),
    );
  }
}
