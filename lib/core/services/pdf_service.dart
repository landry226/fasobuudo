import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/requete_model.dart';
import '../models/juridiction_model.dart';

class PdfService {
  static Future<void> genererRecuRequete(RequeteModel requete) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.notoSansRegular();
    final fontBold = await PdfGoogleFonts.notoSansBold();

    final fmtDate = DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR');
    final fmtDateSimple = DateFormat('dd MMMM yyyy', 'fr_FR');

    final primaryColor = PdfColor.fromHex('#006837');
    final accentColor = PdfColor.fromHex('#D4AF37');
    final redColor = PdfColor.fromHex('#EF1923');
    final greyLight = PdfColor.fromHex('#F5F7FA');
    final greyText = PdfColor.fromHex('#6C757D');
    final darkText = PdfColor.fromHex('#1A1A2E');

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          theme: pw.ThemeData(
            defaultTextStyle: pw.TextStyle(font: font, fontSize: 10, color: darkText),
          ),
        ),
        header: (context) => _buildHeader(fontBold, primaryColor, accentColor, redColor),
        footer: (context) => _buildFooter(font, greyText, context),
        build: (context) => [
          pw.SizedBox(height: 24),

          // Titre du reçu
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: pw.BoxDecoration(
              color: primaryColor,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'REÇU DE DÉPÔT DE REQUÊTE',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 14,
                    color: PdfColors.white,
                    letterSpacing: 1,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Référence : ${requete.numeroReference}',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 11,
                    color: PdfColor.fromHex('#D4AF37'),
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Statut
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: pw.BoxDecoration(
              color: greyLight,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Statut actuel :',
                  style: pw.TextStyle(font: font, color: greyText, fontSize: 10),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: pw.BoxDecoration(
                    color: _statutPdfColor(requete.statut),
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text(
                    requete.statut.label.toUpperCase(),
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 9,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Section Avocat
          _buildSection(
            title: 'INFORMATIONS DE L\'AVOCAT',
            fontBold: fontBold,
            primaryColor: primaryColor,
            accentColor: accentColor,
            rows: [
              _Row('Nom complet', 'Me ${requete.avocatNom}'),
              _Row('Matricule', requete.avocatMatricule),
              _Row('Email', requete.avocatEmail),
            ],
            font: font,
            greyLight: greyLight,
            darkText: darkText,
            greyText: greyText,
          ),

          pw.SizedBox(height: 16),

          // Section Requête
          _buildSection(
            title: 'DÉTAILS DE LA REQUÊTE',
            fontBold: fontBold,
            primaryColor: primaryColor,
            accentColor: accentColor,
            rows: [
              _Row('Titre', requete.titre),
              _Row('Date de dépôt', fmtDate.format(requete.dateDepot)),
              _Row('Juridiction', requete.juridictionNom),
              _Row('Ordre juridictionnel', requete.ordre.label),
              _Row('Degré', requete.degree.label),
              _Row('Procédure', requete.procedureApplicable),
              _Row(
                'Compétences',
                requete.competences.map(_competenceLabel).join(', '),
              ),
            ],
            font: font,
            greyLight: greyLight,
            darkText: darkText,
            greyText: greyText,
          ),

          pw.SizedBox(height: 16),

          // Exposé des faits
          pw.Container(
            width: double.infinity,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  color: accentColor.shade(0.15),
                  child: pw.Text(
                    'EXPOSÉ DES FAITS',
                    style: pw.TextStyle(font: fontBold, fontSize: 10, color: primaryColor),
                  ),
                ),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
                    borderRadius: const pw.BorderRadius.only(
                      bottomLeft: pw.Radius.circular(4),
                      bottomRight: pw.Radius.circular(4),
                    ),
                  ),
                  child: pw.Text(
                    requete.description,
                    style: pw.TextStyle(font: font, fontSize: 10, lineSpacing: 4),
                  ),
                ),
              ],
            ),
          ),

          // Audience
          if (requete.dateAudience != null) ...[
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#F3E5F5'),
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: PdfColor.fromHex('#9C27B0')),
              ),
              child: pw.Row(
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'AUDIENCE PROGRAMMÉE',
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 10,
                          color: PdfColor.fromHex('#6A1B9A'),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        fmtDateSimple.format(requete.dateAudience!),
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 13,
                          color: PdfColor.fromHex('#9C27B0'),
                        ),
                      ),
                      if (requete.salleAudience != null)
                        pw.Text(
                          requete.salleAudience!,
                          style: pw.TextStyle(font: font, fontSize: 10, color: greyText),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // Motif de rejet
          if (requete.statut == RequeteStatut.rejetee &&
              requete.motifRejet != null) ...[
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#FFEBEE'),
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: redColor),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'MOTIF DE REJET',
                    style: pw.TextStyle(font: fontBold, fontSize: 10, color: redColor),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    requete.motifRejet!,
                    style: pw.TextStyle(font: font, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],

          pw.SizedBox(height: 24),

          // Signature block
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Document généré le :', style: pw.TextStyle(font: font, fontSize: 9, color: greyText)),
                  pw.Text(
                    fmtDate.format(DateTime.now()),
                    style: pw.TextStyle(font: fontBold, fontSize: 9, color: darkText),
                  ),
                ],
              ),
              pw.Container(
                width: 160,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'Cachet de la juridiction',
                      style: pw.TextStyle(font: font, fontSize: 9, color: greyText),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 30),
                    pw.Container(
                      width: 100,
                      height: 1,
                      color: PdfColor.fromHex('#DEE2E6'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
      name: 'Recu_${requete.numeroReference}.pdf',
    );
  }

  static pw.Widget _buildHeader(
    pw.Font fontBold,
    PdfColor primaryColor,
    PdfColor accentColor,
    PdfColor redColor,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'FASO BÛÛDO',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 20,
                    color: primaryColor,
                    letterSpacing: 2,
                  ),
                ),
                pw.Text(
                  'La justice plus proche de vous',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 9,
                    color: accentColor,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'BURKINA FASO',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 11,
                    color: primaryColor,
                  ),
                ),
                pw.Text(
                  'Ministère de la Justice',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 9,
                    color: PdfColor.fromHex('#6C757D'),
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          width: double.infinity,
          height: 3,
          child: pw.Row(
            children: [
              pw.Expanded(flex: 1, child: pw.Container(color: primaryColor)),
              pw.Expanded(flex: 1, child: pw.Container(color: redColor)),
              pw.Expanded(flex: 1, child: pw.Container(color: accentColor)),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildFooter(pw.Font font, PdfColor greyText, pw.Context context) {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColor.fromHex('#DEE2E6')),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'FASO BÛÛDO — Système de gestion judiciaire',
              style: pw.TextStyle(font: font, fontSize: 8, color: greyText),
            ),
            pw.Text(
              'Page ${context.pageNumber} / ${context.pagesCount}',
              style: pw.TextStyle(font: font, fontSize: 8, color: greyText),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildSection({
    required String title,
    required pw.Font font,
    required pw.Font fontBold,
    required PdfColor primaryColor,
    required PdfColor accentColor,
    required PdfColor greyLight,
    required PdfColor darkText,
    required PdfColor greyText,
    required List<_Row> rows,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          color: accentColor.shade(0.15),
          child: pw.Text(
            title,
            style: pw.TextStyle(font: fontBold, fontSize: 10, color: primaryColor),
          ),
        ),
        pw.Container(
          width: double.infinity,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
            borderRadius: const pw.BorderRadius.only(
              bottomLeft: pw.Radius.circular(4),
              bottomRight: pw.Radius.circular(4),
            ),
          ),
          child: pw.Table(
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2),
              1: const pw.FlexColumnWidth(2),
            },
            children: rows.asMap().entries.map((entry) {
              final isEven = entry.key.isEven;
              final row = entry.value;
              return pw.TableRow(
                decoration: pw.BoxDecoration(
                  color: isEven ? greyLight : PdfColors.white,
                ),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    child: pw.Text(
                      row.label,
                      style: pw.TextStyle(
                          font: fontBold, fontSize: 9, color: greyText),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    child: pw.Text(
                      row.value,
                      style: pw.TextStyle(
                          font: font, fontSize: 10, color: darkText),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  static PdfColor _statutPdfColor(RequeteStatut statut) {
    switch (statut) {
      case RequeteStatut.enAttente:
        return PdfColor.fromHex('#FF9800');
      case RequeteStatut.enCours:
        return PdfColor.fromHex('#2196F3');
      case RequeteStatut.approuvee:
        return PdfColor.fromHex('#4CAF50');
      case RequeteStatut.rejetee:
        return PdfColor.fromHex('#F44336');
      case RequeteStatut.audienceProgrammee:
        return PdfColor.fromHex('#9C27B0');
      case RequeteStatut.cloturee:
        return PdfColor.fromHex('#6C757D');
    }
  }

  static String _competenceLabel(CompetenceType c) {
    switch (c) {
      case CompetenceType.territoriale:
        return 'Territoriale';
      case CompetenceType.materielle:
        return 'Matérielle';
      case CompetenceType.temporelle:
        return 'Temporelle';
      case CompetenceType.personnelle:
        return 'Personnelle';
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // RAPPORT PÉRIODIQUE
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> genererRapport({
    required List<RequeteModel> requetes,
    required String periode,
    required DateTime dateDebut,
    required DateTime dateFin,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.notoSansRegular();
    final fontBold = await PdfGoogleFonts.notoSansBold();

    final fmt = DateFormat('dd/MM/yyyy', 'fr_FR');
    final fmtLong = DateFormat('dd MMMM yyyy', 'fr_FR');

    final primaryColor = PdfColor.fromHex('#006837');
    final accentColor = PdfColor.fromHex('#D4AF37');
    final redColor = PdfColor.fromHex('#EF1923');
    final greyLight = PdfColor.fromHex('#F5F7FA');
    final greyText = PdfColor.fromHex('#6C757D');
    final darkText = PdfColor.fromHex('#1A1A2E');

    // Filtrer les requêtes sur la période
    final filtered = requetes
        .where((r) =>
            !r.dateDepot.isBefore(dateDebut) &&
            !r.dateDepot.isAfter(dateFin))
        .toList()
      ..sort((a, b) => b.dateDepot.compareTo(a.dateDepot));

    // Statistiques
    final total = filtered.length;
    final enAttente =
        filtered.where((r) => r.statut == RequeteStatut.enAttente).length;
    final enCours =
        filtered.where((r) => r.statut == RequeteStatut.enCours).length;
    final approuvees =
        filtered.where((r) => r.statut == RequeteStatut.approuvee).length;
    final rejetees =
        filtered.where((r) => r.statut == RequeteStatut.rejetee).length;
    final audiences =
        filtered.where((r) => r.statut == RequeteStatut.audienceProgrammee).length;
    final cloturees =
        filtered.where((r) => r.statut == RequeteStatut.cloturee).length;

    // Répartition par ordre juridictionnel
    final parOrdre = <OrdreJuridictionnel, int>{};
    for (final o in OrdreJuridictionnel.values) {
      parOrdre[o] = filtered.where((r) => r.ordre == o).length;
    }

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          theme: pw.ThemeData(
            defaultTextStyle:
                pw.TextStyle(font: font, fontSize: 10, color: darkText),
          ),
        ),
        header: (context) =>
            _buildHeader(fontBold, primaryColor, accentColor, redColor),
        footer: (context) => _buildFooter(font, greyText, context),
        build: (context) => [
          pw.SizedBox(height: 20),

          // Titre du rapport
          pw.Container(
            width: double.infinity,
            padding:
                const pw.EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: pw.BoxDecoration(
              color: primaryColor,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'RAPPORT STATISTIQUE JUDICIAIRE',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 14,
                    color: PdfColors.white,
                    letterSpacing: 1,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Période : $periode  •  Du ${fmtLong.format(dateDebut)} au ${fmtLong.format(dateFin)}',
                  style: pw.TextStyle(
                      font: font, fontSize: 10, color: accentColor),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Généré le ${fmt.format(DateTime.now())}',
                  style: pw.TextStyle(
                      font: font,
                      fontSize: 9,
                      color: PdfColor.fromHex('#FFFFFF99')),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Statistiques globales
          pw.Text(
            'STATISTIQUES GLOBALES',
            style: pw.TextStyle(
                font: fontBold,
                fontSize: 11,
                color: primaryColor,
                letterSpacing: 0.5),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            columnWidths: {
              0: const pw.FlexColumnWidth(1),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(1),
              3: const pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                children: [
                  _StatBox(total.toString(), 'Total', primaryColor, font, fontBold),
                  _StatBox(enAttente.toString(), 'En attente',
                      PdfColor.fromHex('#FF9800'), font, fontBold),
                  _StatBox(approuvees.toString(), 'Approuvées',
                      PdfColor.fromHex('#4CAF50'), font, fontBold),
                  _StatBox(rejetees.toString(), 'Rejetées',
                      PdfColor.fromHex('#F44336'), font, fontBold),
                ],
              ),
              pw.TableRow(
                children: [
                  _StatBox(enCours.toString(), 'En cours',
                      PdfColor.fromHex('#2196F3'), font, fontBold),
                  _StatBox(audiences.toString(), 'Audiences',
                      PdfColor.fromHex('#9C27B0'), font, fontBold),
                  _StatBox(cloturees.toString(), 'Clôturées', greyText, font, fontBold),
                  pw.SizedBox(),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          // Répartition par ordre
          pw.Text(
            'RÉPARTITION PAR ORDRE JURIDICTIONNEL',
            style: pw.TextStyle(
                font: fontBold,
                fontSize: 11,
                color: primaryColor,
                letterSpacing: 0.5),
          ),
          pw.SizedBox(height: 10),
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Table(
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(1),
                2: const pw.FlexColumnWidth(1),
              },
              children: [
                // En-tête
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: greyLight),
                  children: [
                    _TH('Ordre juridictionnel', fontBold, darkText),
                    _TH('Requêtes', fontBold, darkText),
                    _TH('% du total', fontBold, darkText),
                  ],
                ),
                ...parOrdre.entries.map((e) {
                  final pct = total == 0
                      ? '0%'
                      : '${(e.value / total * 100).toStringAsFixed(1)}%';
                  return pw.TableRow(
                    children: [
                      _TD(e.key.label, font, darkText),
                      _TD(e.value.toString(), fontBold, primaryColor),
                      _TD(pct, font, greyText),
                    ],
                  );
                }),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Liste des requêtes
          if (filtered.isNotEmpty) ...[
            pw.Text(
              'LISTE DES REQUÊTES DE LA PÉRIODE (${filtered.length})',
              style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 11,
                  color: primaryColor,
                  letterSpacing: 0.5),
            ),
            pw.SizedBox(height: 10),
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Table(
                columnWidths: {
                  0: const pw.FlexColumnWidth(1.2),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1),
                  4: const pw.FlexColumnWidth(1.2),
                },
                children: [
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: greyLight),
                    children: [
                      _TH('Référence', fontBold, darkText),
                      _TH('Titre', fontBold, darkText),
                      _TH('Avocat', fontBold, darkText),
                      _TH('Date', fontBold, darkText),
                      _TH('Statut', fontBold, darkText),
                    ],
                  ),
                  ...filtered.asMap().entries.map((entry) {
                    final i = entry.key;
                    final r = entry.value;
                    final bg = i.isEven ? PdfColors.white : greyLight;
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(color: bg),
                      children: [
                        _TD(r.numeroReference, fontBold, primaryColor,
                            size: 8),
                        _TD(r.titre, font, darkText, size: 8),
                        _TD('Me ${r.avocatNom}', font, greyText, size: 8),
                        _TD(fmt.format(r.dateDepot), font, greyText,
                            size: 8),
                        _TD(r.statut.label, fontBold,
                            _statutPdfColor(r.statut),
                            size: 8),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ] else
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: greyLight,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Center(
                child: pw.Text(
                  'Aucune requête sur cette période',
                  style: pw.TextStyle(font: font, color: greyText),
                ),
              ),
            ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
      name:
          'Rapport_FASOBUUDO_${periode.replaceAll(' ', '_')}_${fmt.format(DateTime.now())}.pdf',
    );
  }
}

pw.Widget _StatBox(String value, String label, PdfColor color,
    pw.Font font, pw.Font fontBold) {
  return pw.Container(
    margin: const pw.EdgeInsets.all(4),
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(
      color: PdfColors.white,
      border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(value,
            style: pw.TextStyle(
                font: fontBold, fontSize: 22, color: color)),
        pw.SizedBox(height: 2),
        pw.Text(label,
            style: pw.TextStyle(
                font: font,
                fontSize: 9,
                color: PdfColor.fromHex('#6C757D'))),
      ],
    ),
  );
}

pw.Widget _TH(String text, pw.Font fontBold, PdfColor color) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    child: pw.Text(text,
        style: pw.TextStyle(font: fontBold, fontSize: 9, color: color)),
  );
}

pw.Widget _TD(String text, pw.Font font, PdfColor color, {double size = 9}) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: pw.Text(text,
        style: pw.TextStyle(font: font, fontSize: size, color: color)),
  );
}

class _Row {
  final String label;
  final String value;
  const _Row(this.label, this.value);
}
