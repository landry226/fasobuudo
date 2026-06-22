import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../constants/app_colors.dart';

/// Écran d'aperçu PDF avec boutons Partager et Sauvegarder.
class PdfPreviewPage extends StatelessWidget {
  final Future<Uint8List> Function() buildPdf;
  final String filename;

  const PdfPreviewPage({
    super.key,
    required this.buildPdf,
    required this.filename,
  });

  Future<void> _sauvegarder(
      BuildContext context,
      LayoutCallback build,
      PdfPageFormat pageFormat) async {
    try {
      final bytes = await build(pageFormat);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(bytes);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fichier sauvegardé : ${file.path}'),
            backgroundColor: AppColors.statusApprouvee,
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sauvegarde : $e'),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          filename.replaceAll('.pdf', '').replaceAll('_', ' '),
          style: const TextStyle(fontSize: 15),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: PdfPreview(
        build: (format) => buildPdf(),
        pageFormats: const {
          'A4': PdfPageFormat.a4,
        },
        initialPageFormat: PdfPageFormat.a4,
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        pdfFileName: filename,
        actions: [
          PdfPreviewAction(
            icon: const Icon(Icons.save_alt),
            onPressed: _sauvegarder,
          ),
        ],
        loadingWidget: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text('Génération du PDF...'),
            ],
          ),
        ),
      ),
    );
  }
}
