import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import '../../database/sgt_dao.dart';
import '../../models/traslado.dart';
import '../../models/item_traslado.dart';
import '../dashboard/dashboard_screen.dart';

class PdfScreen extends StatefulWidget {
  final int trasladoId;
  const PdfScreen({super.key, required this.trasladoId});

  @override
  State<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<PdfScreen> {
  pdfx.PdfController? _pdfController;
  bool _loading = true;
  String? _error;
  String? _rutaArchivo;
  int _paginaActual = 1;
  int _totalPaginas = 1;

  @override
  void initState() {
    super.initState();
    _generarYMostrarPdf();
  }

  Future<void> _generarYMostrarPdf() async {
    try {
      final traslado = await SgtDao.instance.getTrasladoById(widget.trasladoId);
      final items = await SgtDao.instance.getItemsByTraslado(widget.trasladoId);

      final pdfBytes = await _buildPdf(traslado!, items);

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${traslado.folio}.pdf');
      await file.writeAsBytes(pdfBytes);

      setState(() => _rutaArchivo = file.path);

      final document = await pdfx.PdfDocument.openFile(file.path);
      final totalPaginas = document.pagesCount;

      final controller = pdfx.PdfController(
        document: pdfx.PdfDocument.openFile(file.path),
      );

      if (!mounted) return;
      setState(() {
        _pdfController = controller;
        _totalPaginas = totalPaginas;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _compartirPdf() async {
    if (_rutaArchivo == null) return;
    try {
      final traslado = await SgtDao.instance.getTrasladoById(widget.trasladoId);
      final nombreArchivo = '${traslado!.folio}.pdf';
      await Share.shareXFiles([
        XFile(_rutaArchivo!, name: nombreArchivo, mimeType: 'application/pdf'),
      ], subject: 'Traslado ${traslado.folio}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al compartir: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  Future<void> _guardarPdf() async {
    if (_rutaArchivo == null) return;
    try {
      final traslado = await SgtDao.instance.getTrasladoById(widget.trasladoId);
      final nombreArchivo = '${traslado!.folio}.pdf';

      if (Platform.isAndroid) {
        final deviceInfo = DeviceInfoPlugin();
        final androidInfo = await deviceInfo.androidInfo;
        final sdkInt = androidInfo.version.sdkInt;

        if (sdkInt >= 33) {
          // Android 13+ — guardar en directorio de la app
          final dir = await getExternalStorageDirectory();
          final destino = '${dir!.path}/$nombreArchivo';
          await File(_rutaArchivo!).copy(destino);

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'PDF guardado en: Android/data/com.example.sgt_app/files/$nombreArchivo',
              ),
              backgroundColor: const Color(0xFF22C55E),
              duration: const Duration(seconds: 5),
            ),
          );
          return;
        } else if (sdkInt >= 30) {
          // Android 11-12
          final status = await Permission.manageExternalStorage.request();
          if (!status.isGranted) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Permiso de almacenamiento denegado'),
                backgroundColor: Color(0xFFEF4444),
              ),
            );
            return;
          }
          final destino = '/storage/emulated/0/Download/$nombreArchivo';
          await File(_rutaArchivo!).copy(destino);
        } else {
          // Android 10 y menor
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Permiso de almacenamiento denegado'),
                backgroundColor: Color(0xFFEF4444),
              ),
            );
            return;
          }
          final destino = '/storage/emulated/0/Download/$nombreArchivo';
          await File(_rutaArchivo!).copy(destino);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF guardado en Descargas/$nombreArchivo'),
            backgroundColor: const Color(0xFF22C55E),
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        // Windows
        String? carpeta = await FilePicker.platform.getDirectoryPath(
          dialogTitle: 'Selecciona dónde guardar el PDF',
        );
        if (carpeta == null) return;
        final destino = '$carpeta\\$nombreArchivo';
        await File(_rutaArchivo!).copy(destino);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF guardado en: $destino'),
            backgroundColor: const Color(0xFF22C55E),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  Future<Uint8List> _buildPdf(
    Traslado traslado,
    List<ItemTraslado> items,
  ) async {
    final pdf = pw.Document();

    final Map<String, List<ItemTraslado>> porBodega = {};
    for (final item in items) {
      final bodega = item.bodegaNombre ?? 'Sin bodega';
      porBodega.putIfAbsent(bodega, () => []).add(item);
    }

    for (final key in porBodega.keys) {
      porBodega[key]!.sort((a, b) {
        if (a.prioridad == 'URGENTE' && b.prioridad != 'URGENTE') return -1;
        if (a.prioridad != 'URGENTE' && b.prioridad == 'URGENTE') return 1;
        return 0;
      });
    }

    final tieneNotas = items.any((i) => i.notas != null && i.notas!.isNotEmpty);

    for (final entry in porBodega.entries) {
      final bodegaNombre = entry.key;
      final bodegaItems = entry.value;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.letter,
          margin: const pw.EdgeInsets.all(32),
          header:
              (context) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'SUC. APOPA',
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                      pw.Text(
                        'Página ${context.pageNumber} de ${context.pagesCount}',
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        traslado.folio,
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        traslado.finalizadoEn ?? traslado.iniciadoEn,
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Bodega: $bodegaNombre',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.Divider(),
                  pw.SizedBox(height: 4),
                ],
              ),
          build:
              (context) => [
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  columnWidths:
                      tieneNotas
                          ? {
                            0: const pw.FlexColumnWidth(1.5),
                            1: const pw.FlexColumnWidth(3),
                            2: const pw.FlexColumnWidth(2),
                            3: const pw.FlexColumnWidth(1),
                            4: const pw.FlexColumnWidth(2),
                          }
                          : {
                            0: const pw.FlexColumnWidth(1.5),
                            1: const pw.FlexColumnWidth(3),
                            2: const pw.FlexColumnWidth(2),
                            3: const pw.FlexColumnWidth(1),
                          },
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.blueGrey100,
                      ),
                      children: [
                        _celda('Cantidad', bold: true),
                        _celda('Producto', bold: true),
                        _celda('Fabricante', bold: true),
                        _celda('Prioridad', bold: true),
                        if (tieneNotas) _celda('Notas', bold: true),
                      ],
                    ),
                    ...bodegaItems.map(
                      (item) => pw.TableRow(
                        decoration:
                            item.prioridad == 'URGENTE'
                                ? const pw.BoxDecoration(color: PdfColors.red50)
                                : null,
                        children: [
                          _celda('${item.cantidadValor} ${item.cantidadTipo}'),
                          _celda(item.productoNombre ?? ''),
                          _celda(item.fabricante ?? '-'),
                          _celda(
                            item.prioridad == 'URGENTE'
                                ? 'URGENTE'
                                : 'Estandar',
                          ),
                          if (tieneNotas) _celda(item.notas ?? ''),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Total: ${bodegaItems.length} item(s)',
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
        ),
      );
    }

    return pdf.save();
  }

  pw.Widget _celda(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed:
              () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                (route) => false,
              ),
        ),
        title: const Text(
          'PDF del Traslado',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          if (!_loading && _error == null) ...[
            IconButton(
              icon: const Icon(Icons.share, color: Colors.white),
              tooltip: 'Compartir PDF',
              onPressed: _compartirPdf,
            ),
            if (!Platform.isAndroid)
              IconButton(
                icon: const Icon(Icons.save_alt, color: Colors.white),
                tooltip: 'Guardar PDF',
                onPressed: _guardarPdf,
              ),
          ],
        ],
      ),
      body:
          _loading
              ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Generando PDF...',
                      style: TextStyle(color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              )
              : _error != null
              ? Center(
                child: Text(
                  'Error: $_error',
                  style: const TextStyle(color: Color(0xFFEF4444)),
                ),
              )
              : Column(
                children: [
                  Container(
                    color: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                          ),
                          onPressed:
                              _paginaActual > 1
                                  ? () {
                                    _pdfController?.previousPage(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                  : null,
                        ),
                        Text(
                          'Página $_paginaActual de $_totalPaginas',
                          style: const TextStyle(color: Colors.white),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                          ),
                          onPressed:
                              _paginaActual < _totalPaginas
                                  ? () {
                                    _pdfController?.nextPage(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                  : null,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: pdfx.PdfView(
                      controller: _pdfController!,
                      onPageChanged: (page) {
                        setState(() => _paginaActual = page);
                      },
                    ),
                  ),
                ],
              ),
    );
  }
}
