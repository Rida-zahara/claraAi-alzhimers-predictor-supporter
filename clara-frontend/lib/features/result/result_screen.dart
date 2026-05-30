import 'dart:io' show File;
import 'dart:convert' show base64Decode;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/clara_card.dart';
import 'prediction_model.dart';
import '../reports/pdf_generator.dart';

class ResultScreen extends StatefulWidget {
  final PredictionResult result;
  final XFile? mriImage;

  const ResultScreen({super.key, required this.result, this.mriImage});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late final AnimationController _heroCtrl;
  late final AnimationController _sectionsCtrl;
  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;
  late final Animation<double> _sectionsFade;
  late final Animation<Offset> _sectionsSlide;

  @override
  void initState() {
    super.initState();
    _heroCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _sectionsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));

    _heroFade = CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut);
    _heroScale = Tween<double>(begin: 0.88, end: 1.0)
        .animate(CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOutBack));

    _sectionsFade =
        CurvedAnimation(parent: _sectionsCtrl, curve: Curves.easeOut);
    _sectionsSlide = Tween<Offset>(
            begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _sectionsCtrl, curve: Curves.easeOut));

    _heroCtrl.forward().then((_) => _sectionsCtrl.forward());
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    _sectionsCtrl.dispose();
    super.dispose();
  }

  Color get _stageColor => widget.result.stageColor;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;

    return Scaffold(
      backgroundColor: ClaraColors.bgDeep,
      appBar: AppBar(
        backgroundColor: ClaraColors.bgSurface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 17),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Analysis Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Download PDF Report',
            onPressed: () => _downloadPdf(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 1. Hero prediction card ──────────────────────────────────
            FadeTransition(
              opacity: _heroFade,
              child: ScaleTransition(
                scale: _heroScale,
                child: _PredictionHeroCard(result: r, stageColor: _stageColor),
              ),
            ),
            const SizedBox(height: 16),

            // ── Animated sections ─────────────────────────────────────────
            FadeTransition(
              opacity: _sectionsFade,
              child: SlideTransition(
                position: _sectionsSlide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── 2. Quick stats ──────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                            child: _StatCard(
                          icon: Icons.shield_outlined,
                          label: 'Risk Level',
                          value: r.displayRiskLevel,
                          color: _stageColor,
                        )),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _StatCard(
                          icon: Icons.psychology_outlined,
                          label: 'AI Confidence',
                          value: '${(r.aiConfidence * 100).toStringAsFixed(1)}%',
                          color: ClaraColors.teal,
                        )),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _StatCard(
                          icon: Icons.analytics_outlined,
                          label: 'Probability',
                          value: '${(r.probability * 100).toStringAsFixed(1)}%',
                          color: ClaraColors.info,
                        )),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── 3. AI Fusion Pipeline ───────────────────────────
                    _SectionTitle(
                        icon: Icons.account_tree_outlined,
                        title: 'AI Fusion Pipeline'),
                    const SizedBox(height: 12),
                    _FusionPipelineCard(result: r, stageColor: _stageColor),
                    const SizedBox(height: 24),

                    // ── 3.5 Clinical Assessment (New) ─────────────────────
                    if (r.clinicalAssessment != null) ...[
                      const _SectionTitle(
                          icon: Icons.fact_check_outlined,
                          title: 'Patient Cognitive Assessment'),
                      const SizedBox(height: 12),
                      _ClinicalAssessmentCard(
                          assessment: r.clinicalAssessment!),
                      const SizedBox(height: 24),
                    ],

                    // ── 4. Stage probabilities ──────────────────────────
                    const _SectionTitle(
                        icon: Icons.layers_outlined,
                        title: 'Stage Probabilities'),
                    const SizedBox(height: 12),
                    _StageProbabilitiesCard(
                        result: r, stageColor: _stageColor),
                    const SizedBox(height: 24),

                    // ── 5. Grad-CAM Visualization ────────────────────────
                    if (r.gradcamImageB64 != null) ...[
                      const _SectionTitle(
                          icon: Icons.visibility_outlined,
                          title: 'Neural Activation Heatmap (Grad-CAM)'),
                      const SizedBox(height: 6),
                      const Text(
                        'Visualizes the specific brain regions the AI "looked at" to make this prediction.',
                        style: TextStyle(
                            color: ClaraColors.textMuted,
                            fontSize: 11,
                            height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      _GradCamCard(b64: r.gradcamImageB64!),
                      const SizedBox(height: 24),
                    ],

                    // ── 6. SHAP Explanability ───────────────────────────
                    const _SectionTitle(
                        icon: Icons.bar_chart_outlined,
                        title: 'SHAP Feature Contributions'),
                    const SizedBox(height: 6),
                    const Text(
                      'SHapley Additive exPlanations — key factors driving the prediction',
                      style: TextStyle(
                          color: ClaraColors.textMuted,
                          fontSize: 11,
                          height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    _ShapCard(features: r.topFeatures),
                    const SizedBox(height: 24),

                    // ── 7. MRI preview ──────────────────────────────────
                    if (widget.mriImage != null) ...[
                      const _SectionTitle(
                          icon: Icons.image_search_outlined,
                          title: 'Original MRI Scan'),
                      const SizedBox(height: 12),
                      _MriPreview(imageFile: widget.mriImage!),
                      const SizedBox(height: 24),
                    ],

                    // ── 7. Disclaimer ───────────────────────────────────
                    _DisclaimerCard(),
                    const SizedBox(height: 24),

                    // ── 8. Actions ──────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('New Analysis'),
                            onPressed: () =>
                                Navigator.popUntil(context, (r) => r.isFirst),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.picture_as_pdf_outlined,
                                size: 16),
                            label: const Text('PDF Report'),
                            onPressed: () => _downloadPdf(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadPdf(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await PdfGenerator.generateAndShare(
          result: widget.result, mriImage: widget.mriImage);
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('PDF error: $e'),
        backgroundColor: ClaraColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Prediction Card
// ─────────────────────────────────────────────────────────────────────────────

class _PredictionHeroCard extends StatelessWidget {
  final PredictionResult result;
  final Color stageColor;
  const _PredictionHeroCard(
      {required this.result, required this.stageColor});

  IconData get _icon {
    switch (result.displayRiskLevel) {
      case 'Low':
        return Icons.check_circle_outline;
      case 'Moderate':
        return Icons.info_outline;
      case 'High':
        return Icons.warning_amber_outlined;
      case 'Critical':
        return Icons.dangerous_outlined;
      default:
        return Icons.psychology_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            stageColor.withOpacity(0.12),
            ClaraColors.bgCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: stageColor.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: stageColor.withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Glow icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: stageColor.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: stageColor.withOpacity(0.3), width: 1),
            ),
            child: Icon(_icon, color: stageColor, size: 34),
          ),
          const SizedBox(height: 16),

          // Stage label
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: stageColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: stageColor.withOpacity(0.25)),
            ),
            child: Text(
              result.clinicalAssessment != null ? 'CLINICAL APPRAISAL' : 'AI DIAGNOSIS',
              style: TextStyle(
                  color: stageColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5),
            ),
          ),
          const SizedBox(height: 10),

          // Prediction text
          Text(
            result.displayStage,
            style: TextStyle(
              color: stageColor,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          if (result.clinicalAssessment != null && result.displayStage != result.prediction)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'AI Model predicts ${result.prediction}',
                style: TextStyle(
                  color: stageColor.withOpacity(0.7),
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),


          const SizedBox(height: 6),

          Text(
            '${(result.probability * 100).toStringAsFixed(1)}% probability · ${(result.aiConfidence * 100).toStringAsFixed(0)}% AI confidence',
            style: const TextStyle(
                color: ClaraColors.textSecondary,
                fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick Stat Card
// ─────────────────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: ClaraColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClaraColors.bgBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 14)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: ClaraColors.textMuted, fontSize: 9),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Fusion Pipeline Card
// ─────────────────────────────────────────────────────────────────────────────

class _FusionPipelineCard extends StatelessWidget {
  final PredictionResult result;
  final Color stageColor;
  const _FusionPipelineCard(
      {required this.result, required this.stageColor});

  @override
  Widget build(BuildContext context) {
    return ClaraCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Pipeline flow
          Row(
            children: [
              Expanded(
                  child: _PipelineNode(
                icon: Icons.image_search_outlined,
                label: 'ResNet18',
                subtitle: 'MRI Features',
                color: ClaraColors.navy,
                accentColor: ClaraColors.info,
              )),
              _Arrow(),
              Expanded(
                  child: _PipelineNode(
                icon: Icons.account_tree_outlined,
                label: 'MLP',
                subtitle: 'Clinical Data',
                color: ClaraColors.navy,
                accentColor: ClaraColors.teal,
              )),
              _Arrow(),
              Expanded(
                  child: _PipelineNode(
                icon: Icons.merge_outlined,
                label: 'Fusion',
                subtitle: 'Combined',
                color: ClaraColors.navy,
                accentColor: ClaraColors.warning,
              )),
              _Arrow(),
              Expanded(
                  child: _PipelineNode(
                icon: Icons.flag_outlined,
                label: 'Result',
                subtitle: result.prediction.split(' ').first,
                color: stageColor.withOpacity(0.15),
                accentColor: stageColor,
                isResult: true,
              )),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // SHAP explanation header
          Row(
            children: [
              const Icon(Icons.info_outline,
                  color: ClaraColors.textMuted, size: 13),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'The Fusion Model combines CNN image features (ResNet18) with '
                  'tabular clinical features (MLP) to produce the final Alzheimer\'s staging prediction.',
                  style: TextStyle(
                      color: ClaraColors.textSecondary,
                      fontSize: 11,
                      height: 1.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PipelineNode extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Color accentColor;
  final bool isResult;
  const _PipelineNode({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.accentColor,
    this.isResult = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: accentColor.withOpacity(isResult ? 0.5 : 0.2),
                width: isResult ? 1.5 : 1),
          ),
          child: Icon(icon, color: accentColor, size: 18),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: TextStyle(
                color: isResult ? accentColor : ClaraColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        Text(subtitle,
            style: const TextStyle(
                color: ClaraColors.textMuted, fontSize: 9),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 22),
      child: Icon(Icons.chevron_right_rounded,
          color: ClaraColors.bgBorder, size: 18),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stage Probabilities Card
// ─────────────────────────────────────────────────────────────────────────────

class _StageProbabilitiesCard extends StatelessWidget {
  final PredictionResult result;
  final Color stageColor;
  const _StageProbabilitiesCard(
      {required this.result, required this.stageColor});

  @override
  Widget build(BuildContext context) {
    return ClaraCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: result.displayProbabilities.entries.map((e) {
          final isSelected = e.key == result.displayStage;
          final color = isSelected ? stageColor : ClaraColors.bgBorder;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (isSelected)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 7),
                            decoration: BoxDecoration(
                                color: stageColor, shape: BoxShape.circle),
                          ),
                        Text(
                          e.key,
                          style: TextStyle(
                            color: isSelected
                                ? ClaraColors.textPrimary
                                : ClaraColors.textSecondary,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: stageColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Predicted',
                              style: TextStyle(
                                  color: stageColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '${(e.value * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: isSelected ? stageColor : ClaraColors.textMuted,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: e.value),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOut,
                    builder: (_, val, __) => LinearProgressIndicator(
                      value: val,
                      backgroundColor: ClaraColors.bgBorder,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          isSelected ? stageColor : ClaraColors.bgCardAlt),
                      minHeight: 7,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Clinical Assessment Card  — structured "Patient Cognitive Assessment Result"
// ─────────────────────────────────────────────────────────────────────────────

class _ClinicalAssessmentCard extends StatelessWidget {
  final ClinicalAssessment assessment;
  const _ClinicalAssessmentCard({required this.assessment});

  Color get _accentColor {
    switch (assessment.stage) {
      case 'Non Demented':
        return const Color(0xFF34D399);
      case 'Very Mild Demented':
        return const Color(0xFF4ECDC4);
      case 'Mild Demented':
        return const Color(0xFFFBBF24);
      case 'Moderate Demented':
        return const Color(0xFFF87171);
      default:
        return ClaraColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUnknown = assessment.stage == 'Unknown';
    final color = isUnknown ? ClaraColors.textMuted : _accentColor;

    return ClaraCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.assignment_outlined, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patient Cognitive Assessment Result',
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const Text(
                      'CDR/MMSE Clinical Classification',
                      style: TextStyle(
                          color: ClaraColors.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── CDR / MMSE Score Pills ─────────────────────────────────────────
          Row(
            children: [
              _ScorePill(
                  label: 'CDR Score',
                  value: assessment.cdrScore.toString(),
                  color: color),
              const SizedBox(width: 10),
              _ScorePill(
                  label: 'MMSE Score',
                  value: assessment.mmseScore.toStringAsFixed(0),
                  color: color),
            ],
          ),
          const SizedBox(height: 16),

          // ── Predicted Stage Badge ─────────────────────────────────────────
          Row(
            children: [
              const Text(
                'Predicted Stage: ',
                style: TextStyle(
                  color: ClaraColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Text(
                  isUnknown ? 'Unknown' : assessment.stageKey,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // ── Clinical Interpretation ───────────────────────────────────────
          Row(
            children: [
              Icon(Icons.local_hospital_outlined, color: color, size: 14),
              const SizedBox(width: 8),
              Text(
                'Clinical Interpretation',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.18)),
            ),
            child: Text(
              assessment.interpretation,
              style: const TextStyle(
                color: ClaraColors.textSecondary,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),

          // ── Confidence Note ───────────────────────────────────────────────
          if (assessment.confidenceNote.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ClaraColors.info.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: ClaraColors.info.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.verified_outlined,
                      color: ClaraColors.info, size: 13),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Confidence Note',
                          style: TextStyle(
                            color: ClaraColors.info,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          assessment.confidenceNote,
                          style: const TextStyle(
                            color: ClaraColors.textMuted,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ScorePill(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHAP Chart Card
// ─────────────────────────────────────────────────────────────────────────────

class _ShapCard extends StatelessWidget {
  final List<FeatureImpact> features;
  const _ShapCard({required this.features});

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) {
      return ClaraCard(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text('No SHAP data available',
              style: TextStyle(color: ClaraColors.textMuted)),
        ),
      );
    }

    final maxImpact =
        features.map((f) => f.impact).reduce((a, b) => a > b ? a : b);

    return ClaraCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...features.asMap().entries.map((entry) {
            final f = entry.value;
            final pct = maxImpact > 0 ? (f.impact / maxImpact) : 0.0;
            final isPositive = f.direction == 'positive';
            final barColor =
                isPositive ? ClaraColors.teal : ClaraColors.danger;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: barColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                _formatFeature(f.feature),
                                style: const TextStyle(
                                    color: ClaraColors.textSecondary,
                                    fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Row(
                        children: [
                          Icon(
                            isPositive
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            color: barColor,
                            size: 11,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            f.impact.toStringAsFixed(3),
                            style: TextStyle(
                                color: barColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: pct.clamp(0.0, 1.0)),
                    duration: Duration(milliseconds: 600 + entry.key * 100),
                    curve: Curves.easeOut,
                    builder: (_, val, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: val,
                        backgroundColor: ClaraColors.bgBorder,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(barColor),
                        minHeight: 7,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 6),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ShapLegend(
                  color: ClaraColors.teal,
                  label: '↑ Increases risk'),
              const SizedBox(width: 24),
              _ShapLegend(
                  color: ClaraColors.danger,
                  label: '↓ Decreases risk'),
            ],
          ),
        ],
      ),
    );
  }

  String _formatFeature(String raw) {
    // Convert 'Difficultycompletingtasks' → 'Difficulty Completing Tasks'
    final spaced =
        raw.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m[0]}');
    return spaced
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ')
        .trim();
  }
}

class _ShapLegend extends StatelessWidget {
  final Color color;
  final String label;
  const _ShapLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                color: ClaraColors.textSecondary, fontSize: 10)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MRI Preview
// ─────────────────────────────────────────────────────────────────────────────

class _MriPreview extends StatelessWidget {
  final XFile imageFile;
  const _MriPreview({required this.imageFile});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: ClaraColors.bgCard,
          border: Border.all(color: ClaraColors.bgBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: kIsWeb
            ? Image.network(imageFile.path, fit: BoxFit.cover)
            : Image.file(File(imageFile.path), fit: BoxFit.cover),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Grad-CAM Card
// ─────────────────────────────────────────────────────────────────────────────

class _GradCamCard extends StatelessWidget {
  final String b64;
  const _GradCamCard({required this.b64});

  @override
  Widget build(BuildContext context) {
    return ClaraCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              base64Decode(b64),
              fit: BoxFit.cover,
              width: double.infinity,
              height: 250,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _HeatmapKey(color: Colors.red, label: 'Highest Focus'),
              SizedBox(width: 16),
              _HeatmapKey(color: Colors.blue, label: 'Lowest Focus'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeatmapKey extends StatelessWidget {
  final Color color;
  final String label;
  const _HeatmapKey({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: ClaraColors.textMuted, fontSize: 10)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Disclaimer
// ─────────────────────────────────────────────────────────────────────────────

class _DisclaimerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClaraColors.warning.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ClaraColors.warning.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline,
              color: ClaraColors.warning, size: 14),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Clinical Decision Support Tool Only — Results must be reviewed '
              'and verified by a qualified neurologist before any diagnostic '
              'or treatment decisions are made.',
              style: TextStyle(
                  color: ClaraColors.warning,
                  fontSize: 11,
                  height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Title
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: ClaraColors.teal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: ClaraColors.teal, size: 15),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                color: ClaraColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}
