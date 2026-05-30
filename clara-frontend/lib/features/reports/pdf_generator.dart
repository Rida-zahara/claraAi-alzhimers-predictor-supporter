import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../result/prediction_model.dart';

class PdfGenerator {
  static Future<void> generateAndShare({
    required PredictionResult result,
    XFile? mriImage,
  }) async {
    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: await PdfGoogleFonts.robotoRegular(),
        bold: await PdfGoogleFonts.robotoBold(),
      ),
    );

    // ── Pre-process Stage Color ──
    final stageColor = _pdfColor(result.displayRiskLevel);
    final now = DateFormat('MMMM dd, yyyy HH:mm').format(DateTime.now());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) => [
          // ── Header ──
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#0F1826'),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('ClaraAI',
                          style: pw.TextStyle(
                              fontSize: 22,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#4ECDC4'))),
                      pw.SizedBox(height: 2),
                      pw.Text('Alzheimer Detection Report',
                          style: const pw.TextStyle(
                              fontSize: 11, color: PdfColors.white)),
                      pw.SizedBox(height: 4),
                      pw.Text('Generated: $now',
                          style: const pw.TextStyle(
                              fontSize: 9, color: PdfColors.grey)),
                    ]),
                pw.Column(children: [
                  pw.Container(
                    width: 50,
                    height: 50,
                    decoration: const pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        color: PdfColors.white),
                    child: pw.Center(
                        child: pw.Text('AI',
                            style: pw.TextStyle(
                                color: PdfColor.fromHex('#4ECDC4'),
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 16))),
                  ),
                ]),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // ── Prediction result ──
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: stageColor, width: 1.5),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
            ),
            child: pw.Column(
              children: [
                pw.Text(
                    result.clinicalAssessment != null
                        ? 'CLINICAL APPRAISAL: ${result.displayStage}'
                        : 'AI DIAGNOSIS: ${result.displayStage}',
                    style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: stageColor),
                    textAlign: pw.TextAlign.center),
                if (result.clinicalAssessment != null &&
                    result.displayStage != result.prediction)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 4),
                    child: pw.Text(
                      'Primary AI Model predicted: ${result.prediction}',
                      style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                          fontStyle: pw.FontStyle.italic),
                    ),
                  ),
                pw.SizedBox(height: 12),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    _statCol(
                        'Probability',
                        '${(result.probability * 100).toStringAsFixed(1)}%',
                        stageColor),
                    _divider(),
                    _statCol('Risk Level', result.displayRiskLevel, stageColor),
                    _divider(),
                    _statCol(
                        'AI Confidence',
                        '${(result.aiConfidence * 100).toStringAsFixed(1)}%',
                        stageColor),
                  ],
                ),
              ],
            ),

          ),
          pw.SizedBox(height: 24),

          // ── Clinical Assessment (Structured Report) ──
          if (result.clinicalAssessment != null) ...[
            _sectionTitle('Patient Cognitive Assessment Result'),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(15),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#E0F2F1'),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // CDR and MMSE scores
                  pw.Row(children: [
                    pw.Text('CDR Score: ',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text(
                        '${result.clinicalAssessment!.cdrScore}',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(width: 24),
                    pw.Text('MMSE Score: ',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text(
                        '${result.clinicalAssessment!.mmseScore.toStringAsFixed(0)}',
                        style: const pw.TextStyle(fontSize: 10)),
                  ]),
                  pw.SizedBox(height: 8),
                  // Predicted stage key badge
                  pw.Row(children: [
                    pw.Text('Predicted Stage: ',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#B2DFDB'),
                        borderRadius:
                            const pw.BorderRadius.all(pw.Radius.circular(10)),
                      ),
                      child: pw.Text(
                        result.clinicalAssessment!.stageKey,
                        style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColor.fromHex('#00695C')),
                      ),
                    ),
                  ]),
                  pw.SizedBox(height: 10),
                  pw.Text('Clinical Interpretation:',
                      style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#00695C'))),
                  pw.SizedBox(height: 3),
                  pw.Text(result.clinicalAssessment!.interpretation,
                      style: const pw.TextStyle(
                          fontSize: 9, color: PdfColors.black)),
                  if (result.clinicalAssessment!.confidenceNote.isNotEmpty) ...[
                    pw.SizedBox(height: 10),
                    pw.Container(
                      padding: const pw.EdgeInsets.all(8),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#E3F2FD'),
                        borderRadius:
                            const pw.BorderRadius.all(pw.Radius.circular(6)),
                      ),
                      child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Confidence Note:',
                                style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.bold,
                                    color: PdfColor.fromHex('#1565C0'))),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              result.clinicalAssessment!.confidenceNote,
                              style: const pw.TextStyle(
                                  fontSize: 8,
                                  color: PdfColors.blueGrey700),
                            ),
                          ]),
                    ),
                  ],
                ],
              ),
            ),
            pw.SizedBox(height: 24),
          ],

          // ── Detailed Clinical Markers ──
          _sectionTitle('Patient Clinical History'),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey200),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Column(
              children: [
                _markerRow('Age', '${result.clinicalDataInput['Age'] ?? 'N/A'} yrs', 'Functional (FAQ)', '${result.clinicalDataInput['FAQ'] ?? 0}'),
                _markerRow('Education', '${result.clinicalDataInput['Education'] ?? 'N/A'} yrs', 'Depression (GDS)', '${result.clinicalDataInput['GDS'] ?? 0}'),
                _markerRow('Family Hist.', result.clinicalDataInput['FamilyHistory'] == 1 ? 'Yes' : 'No', 'Diabetes', result.clinicalDataInput['Diabetes'] == 1 ? 'Yes' : 'No'),
                _markerRow('Blood Pressure', '${result.clinicalDataInput['BP_Sys'] ?? 'N/A'}/${result.clinicalDataInput['BP_Dia'] ?? 'N/A'}', 'Smoking', result.clinicalDataInput['Smoking'] == 1 ? 'Yes' : 'No'),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // ── Stage probabilities ──
          _sectionTitle('Stage Probabilities'),
          pw.SizedBox(height: 10),
          ...result.stageProbabilities.entries.map((e) {
            final isSelected = e.key == result.displayStage;
            return pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 4),
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(e.key,
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: isSelected
                                      ? pw.FontWeight.bold
                                      : pw.FontWeight.normal)),
                          pw.Text(
                              '${(e.value * 100).toStringAsFixed(1)}%',
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: isSelected
                                      ? stageColor
                                      : PdfColors.grey600)),
                        ]),
                    pw.SizedBox(height: 3),
                    pw.LinearProgressIndicator(
                      value: e.value,
                      backgroundColor: PdfColors.grey200,
                      valueColor:
                          isSelected ? stageColor : PdfColors.grey400,
                    ),
                  ]),
            );
          }),
          pw.SizedBox(height: 24),

          // ── SHAP Features ──
          _sectionTitle('Key Feature Contributions (SHAP)'),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration:
                    const pw.BoxDecoration(color: PdfColors.grey100),
                children: [
                  _tableCell('Feature', bold: true),
                  _tableCell('Impact', bold: true),
                  _tableCell('Direction', bold: true),
                ],
              ),
              ...result.topFeatures.map((f) => pw.TableRow(children: [
                    _tableCell(f.feature),
                    _tableCell(f.impact.toStringAsFixed(4)),
                    _tableCell(f.direction.toUpperCase()),
                  ])),
            ],
          ),
          pw.SizedBox(height: 24),

          // ── Disclaimer ──
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#FFF8E1'),
              borderRadius:
                  const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('[!] ',
                    style: pw.TextStyle(
                        fontSize: 10, fontWeight: pw.FontWeight.bold)),
                pw.Expanded(
                  child: pw.Text(
                    'CLINICAL DISCLAIMER: This AI-generated report is a decision support tool only. '
                    'All findings must be reviewed and verified by a qualified neurologist or physician '
                    'before any diagnostic or treatment decisions are made. ClaraAI does not replace '
                    'professional medical judgment.',
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.brown700),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Footer
          pw.Center(
            child: pw.Text('ClaraAI v1.0.0 · Alzheimer Detection System · For Clinical Use Only',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
          ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          'ClaraAI_Report_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.pdf',
    );
  }

  static PdfColor _pdfColor(String risk) {
    switch (risk) {
      case 'Low': return PdfColor.fromHex('#34D399');
      case 'Moderate': return PdfColor.fromHex('#4ECDC4');
      case 'High': return PdfColor.fromHex('#FBBF24');
      case 'Critical': return PdfColor.fromHex('#F87171');
      default: return PdfColor.fromHex('#4ECDC4');
    }
  }

  static pw.Widget _statCol(String label, String value, PdfColor color) {
    return pw.Column(children: [
      pw.Text(value,
          style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: color)),
      pw.SizedBox(height: 3),
      pw.Text(label,
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
    ]);
  }

  static pw.Widget _markerRow(String l1, String v1, String l2, String v2) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Row(children: [
              pw.Text('$l1: ', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
              pw.Text(v1, style: const pw.TextStyle(fontSize: 9)),
            ]),
          ),
          pw.Expanded(
            child: pw.Row(children: [
              pw.Text('$l2: ', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
              pw.Text(v2, style: const pw.TextStyle(fontSize: 9)),
            ]),
          ),
        ],
      ),
    );
  }

  static pw.Widget _divider() {
    return pw.Container(
        width: 1, height: 30, color: PdfColors.grey300);
  }

  static pw.Widget _sectionTitle(String title) {
    return pw.Text(title,
        style: pw.TextStyle(
            fontSize: 13, fontWeight: pw.FontWeight.bold));
  }

  static pw.Widget _tableCell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text,
          style: bold
              ? pw.TextStyle(
                  fontWeight: pw.FontWeight.bold, fontSize: 9)
              : const pw.TextStyle(fontSize: 9)),
    );
  }
}
