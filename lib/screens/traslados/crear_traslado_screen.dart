import 'package:flutter/material.dart';
import '../../database/sgt_dao.dart';
import '../../models/session.dart';
import '../../models/traslado.dart';
import '../../models/bitacora.dart';
import 'detalle_traslado_screen.dart';
import '../../database/database_helper.dart';

class CrearTrasladoScreen extends StatefulWidget {
  const CrearTrasladoScreen({super.key});

  @override
  State<CrearTrasladoScreen> createState() => _CrearTrasladoScreenState();
}

class _CrearTrasladoScreenState extends State<CrearTrasladoScreen> {
  bool _loading = false;

  Future<void> _crearTraslado() async {
    setState(() => _loading = true);

    final folio = await SgtDao.instance.generarFolio();
    final ahora = DatabaseHelper.ahora();

    final traslado = Traslado(
      folio: folio,
      userId: Session.instance.userId!,
      estado: 'ABIERTO',
      iniciadoEn: ahora,
    );

    final id = await SgtDao.instance.insertTraslado(traslado);

    await SgtDao.instance.insertBitacora(
      Bitacora(
        userId: Session.instance.userId!,
        accion: 'CREAR_TRASLADO',
        descripcion: 'Se creó el traslado $folio',
        createdAt: ahora,
      ),
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => DetalleTrasladoScreen(trasladoId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text(
          'Nuevo Traslado',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_box_outlined,
                size: 80,
                color: Color(0xFF3B82F6),
              ),
              const SizedBox(height: 24),
              const Text(
                'Crear nuevo traslado',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Se generará un folio automático y podrás agregar productos al traslado.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _crearTraslado,
                  icon:
                      _loading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Icon(Icons.add),
                  label: const Text(
                    'Crear Traslado',
                    style: TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
