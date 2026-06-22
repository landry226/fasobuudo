import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/requete_model.dart';
import '../models/juridiction_model.dart';

class PdfService {
  static Future<Uint8List> genererRecuRequete(RequeteModel requete) async {
    final pdf = pw.Document();
    final font = pw.Font.helvetica();
    final fontBold = pw.Font.helveticaBold();

    final fmtDate = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    final fmtDateSimple = DateFormat('dd MMM yyyy', 'fr_FR');

    // Couleurs du drapeau du Burkina Faso
    final bfRed    = PdfColor.fromHex('#EF2B2D');
    final bfYellow = PdfColor.fromHex('#FCD116');
    final bfGreen  = PdfColor.fromHex('#009A44');
    final white    = PdfColors.white;
    final darkText = PdfColor.fromHex('#1A1A2E');
    final greyText = PdfColor.fromHex('#6C757D');
    final greyLight = PdfColor.fromHex('#F8F9FA');

    // Tronquer la description si trop longue pour tenir sur une page
    final desc = requete.description.length > 420
        ? '${requete.description.substring(0, 417)}...'
        : requete.description;

    // Couleur principale du bandeau selon le statut
    final estRejetee = requete.statut == RequeteStatut.rejetee;
    final bandeauColor = estRejetee ? bfRed : bfGreen;
    // Couleur du badge de statut : contraste avec le bandeau
    final badgeColor = estRejetee ? bfYellow : bfRed;
    // Couleur de la référence dans le bandeau
    final refColor = estRejetee ? white : bfYellow;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ── Bande tricolore haut ─────────────────────────────────────
            pw.Row(children: [
              pw.Expanded(child: pw.Container(height: 10, color: bfRed)),
              pw.Expanded(child: pw.Container(height: 10, color: bfYellow)),
              pw.Expanded(child: pw.Container(height: 10, color: bfGreen)),
            ]),

            // ── Contenu ──────────────────────────────────────────────────
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(28, 14, 28, 14),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // En-tête
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('FASO BUUDO',
                                style: pw.TextStyle(
                                    font: fontBold,
                                    fontSize: 22,
                                    color: bfGreen,
                                    letterSpacing: 2)),
                            pw.Text('La justice plus proche de vous',
                                style: pw.TextStyle(
                                    font: font,
                                    fontSize: 9,
                                    color: bfRed)),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text('BURKINA FASO',
                                style: pw.TextStyle(
                                    font: fontBold,
                                    fontSize: 10,
                                    color: bfRed)),
                            pw.Text('Ministere de la Justice',
                                style: pw.TextStyle(
                                    font: font,
                                    fontSize: 8,
                                    color: greyText)),
                          ],
                        ),
                      ],
                    ),

                    pw.SizedBox(height: 12),

                    // Bandeau titre — couleur selon statut (rouge si rejetée, vert sinon)
                    pw.Container(
                      width: double.infinity,
                      color: bandeauColor,
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('RECU DE DEPOT DE REQUETE',
                                  style: pw.TextStyle(
                                      font: fontBold,
                                      fontSize: 12,
                                      color: white,
                                      letterSpacing: 0.8)),
                              pw.SizedBox(height: 2),
                              pw.Text('Ref : ${requete.numeroReference}',
                                  style: pw.TextStyle(
                                      font: fontBold,
                                      fontSize: 10,
                                      color: refColor)),
                            ],
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: pw.BoxDecoration(
                              color: badgeColor,
                              borderRadius: pw.BorderRadius.circular(10),
                            ),
                            child: pw.Text(
                              requete.statut.label.toUpperCase(),
                              style: pw.TextStyle(
                                  font: fontBold,
                                  fontSize: 8,
                                  color: estRejetee ? darkText : white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    pw.SizedBox(height: 10),

                    // Deux colonnes : Avocat | Juridiction
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: _buildCompactSection(
                            title: 'AVOCAT CONSEIL',
                            titleBg: bfRed,
                            font: font,
                            fontBold: fontBold,
                            darkText: darkText,
                            greyText: greyText,
                            greyLight: greyLight,
                            rows: [
                              _Row('Nom', 'Me ${requete.avocatNom}'),
                              _Row('Matricule', requete.avocatMatricule),
                              _Row('Email', requete.avocatEmail),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 10),
                        pw.Expanded(
                          child: _buildCompactSection(
                            title: 'JURIDICTION',
                            titleBg: bfGreen,
                            font: font,
                            fontBold: fontBold,
                            darkText: darkText,
                            greyText: greyText,
                            greyLight: greyLight,
                            rows: [
                              _Row('Juridiction', requete.juridictionNom),
                              _Row('Ordre', requete.ordre.label),
                              _Row('Degre', requete.degree.label),
                              _Row('Procedure', requete.procedureApplicable),
                            ],
                          ),
                        ),
                      ],
                    ),

                    pw.SizedBox(height: 8),

                    // Compétences — fond jaune
                    pw.Container(
                      width: double.infinity,
                      color: bfYellow,
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: pw.RichText(
                        text: pw.TextSpan(children: [
                          pw.TextSpan(
                              text: 'Competences : ',
                              style: pw.TextStyle(
                                  font: fontBold,
                                  fontSize: 9,
                                  color: darkText)),
                          pw.TextSpan(
                              text: requete.competences
                                  .map(_competenceLabel)
                                  .join(' | '),
                              style: pw.TextStyle(
                                  font: font,
                                  fontSize: 9,
                                  color: darkText)),
                        ]),
                      ),
                    ),

                    pw.SizedBox(height: 8),

                    // Exposé des faits
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          width: double.infinity,
                          color: bfYellow,
                          padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          child: pw.Text('EXPOSE DES FAITS',
                              style: pw.TextStyle(
                                  font: fontBold,
                                  fontSize: 9,
                                  color: darkText)),
                        ),
                        pw.Container(
                          width: double.infinity,
                          padding: const pw.EdgeInsets.all(10),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                                color: PdfColor.fromHex('#DEE2E6')),
                          ),
                          child: pw.Text(desc,
                              style: pw.TextStyle(
                                  font: font,
                                  fontSize: 9,
                                  lineSpacing: 3,
                                  color: darkText)),
                        ),
                      ],
                    ),

                    // Audience
                    if (requete.dateAudience != null) ...[
                      pw.SizedBox(height: 8),
                      pw.Container(
                        width: double.infinity,
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromHex('#E8F5E9'),
                          border: pw.Border.all(color: bfGreen),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Row(children: [
                          pw.Text('AUDIENCE : ',
                              style: pw.TextStyle(
                                  font: fontBold,
                                  fontSize: 9,
                                  color: bfGreen)),
                          pw.Text(
                              fmtDateSimple.format(requete.dateAudience!),
                              style: pw.TextStyle(
                                  font: fontBold,
                                  fontSize: 9,
                                  color: darkText)),
                          if (requete.salleAudience != null)
                            pw.Text(' — ${requete.salleAudience}',
                                style: pw.TextStyle(
                                    font: font,
                                    fontSize: 9,
                                    color: greyText)),
                        ]),
                      ),
                    ],

                    // Motif de rejet
                    if (requete.statut == RequeteStatut.rejetee &&
                        requete.motifRejet != null) ...[
                      pw.SizedBox(height: 8),
                      pw.Container(
                        width: double.infinity,
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromHex('#FFEBEE'),
                          border: pw.Border.all(color: bfRed),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('MOTIF DE REJET',
                                style: pw.TextStyle(
                                    font: fontBold,
                                    fontSize: 9,
                                    color: bfRed)),
                            pw.SizedBox(height: 2),
                            pw.Text(requete.motifRejet!,
                                style: pw.TextStyle(
                                    font: font,
                                    fontSize: 9,
                                    color: darkText)),
                          ],
                        ),
                      ),
                    ],

                    pw.Spacer(),

                    // Pied de page
                    pw.Divider(
                        color: PdfColor.fromHex('#DEE2E6'), height: 1),
                    pw.SizedBox(height: 6),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                                'Depose le : ${fmtDate.format(requete.dateDepot)}',
                                style: pw.TextStyle(
                                    font: font,
                                    fontSize: 8,
                                    color: greyText)),
                            pw.Text(
                                'Genere le : ${fmtDate.format(DateTime.now())}',
                                style: pw.TextStyle(
                                    font: font,
                                    fontSize: 8,
                                    color: greyText)),
                          ],
                        ),
                        pw.Container(
                          width: 130,
                          padding: const pw.EdgeInsets.all(8),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                                color: PdfColor.fromHex('#DEE2E6')),
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Column(
                            children: [
                              pw.Text('Cachet de la juridiction',
                                  style: pw.TextStyle(
                                      font: font,
                                      fontSize: 8,
                                      color: greyText),
                                  textAlign: pw.TextAlign.center),
                              pw.SizedBox(height: 22),
                              pw.Container(
                                  width: 80,
                                  height: 1,
                                  color:
                                      PdfColor.fromHex('#DEE2E6')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Bande tricolore bas ──────────────────────────────────────
            pw.Row(children: [
              pw.Expanded(child: pw.Container(height: 10, color: bfRed)),
              pw.Expanded(child: pw.Container(height: 10, color: bfYellow)),
              pw.Expanded(child: pw.Container(height: 10, color: bfGreen)),
            ]),
          ],
        ),
      ),
    );

    return pdf.save();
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

  static pw.Widget _buildCompactSection({
    required String title,
    required PdfColor titleBg,
    required pw.Font font,
    required pw.Font fontBold,
    required PdfColor darkText,
    required PdfColor greyText,
    required PdfColor greyLight,
    required List<_Row> rows,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: double.infinity,
          color: titleBg,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: pw.Text(title,
              style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 8,
                  color: PdfColors.white,
                  letterSpacing: 0.5)),
        ),
        pw.Container(
          width: double.infinity,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColor.fromHex('#DEE2E6')),
          ),
          child: pw.Column(
            children: rows.asMap().entries.map((e) {
              final isEven = e.key.isEven;
              return pw.Container(
                color: isEven ? greyLight : PdfColors.white,
                padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(
                      width: 58,
                      child: pw.Text('${e.value.label} :',
                          style: pw.TextStyle(
                              font: fontBold,
                              fontSize: 8,
                              color: greyText)),
                    ),
                    pw.Expanded(
                      child: pw.Text(e.value.value,
                          style: pw.TextStyle(
                              font: font,
                              fontSize: 8,
                              color: darkText)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  static PdfColor _statutPdfColor(RequeteStatut statut) {
    // Couleurs harmonisées avec le drapeau BF
    switch (statut) {
      case RequeteStatut.enAttente:
        return PdfColor.fromHex('#FCD116'); // jaune BF
      case RequeteStatut.enCours:
        return PdfColor.fromHex('#FCD116'); // jaune BF
      case RequeteStatut.approuvee:
        return PdfColor.fromHex('#009A44'); // vert BF
      case RequeteStatut.rejetee:
        return PdfColor.fromHex('#EF2B2D'); // rouge BF
      case RequeteStatut.audienceProgrammee:
        return PdfColor.fromHex('#009A44'); // vert BF
      case RequeteStatut.cloturee:
        return PdfColor.fromHex('#6C757D'); // gris neutre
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

  static Future<Uint8List> genererRapport({
    required List<RequeteModel> requetes,
    required String periode,
    required DateTime dateDebut,
    required DateTime dateFin,
  }) async {
    final pdf = pw.Document();
    final font = pw.Font.helvetica();
    final fontBold = pw.Font.helveticaBold();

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

    return pdf.save();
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
