import 'package:flutter/material.dart';

class FeatureImpact {
  final String feature;
  final double impact;
  final String direction;

  const FeatureImpact({
    required this.feature,
    required this.impact,
    required this.direction,
  });

  factory FeatureImpact.fromJson(Map<String, dynamic> json) => FeatureImpact(
        feature: json['feature'] as String,
        impact: (json['impact'] as num).toDouble(),
        direction: json['direction'] as String? ?? 'positive',
      );
}

class ClinicalAssessment {
  final String stage;
  final String stageKey;        // e.g. "NonDemented", "VeryMildDemented"
  final String interpretation;
  final double cdrScore;
  final double mmseScore;
  final String confidenceNote;

  const ClinicalAssessment({
    required this.stage,
    required this.stageKey,
    required this.interpretation,
    required this.cdrScore,
    required this.mmseScore,
    required this.confidenceNote,
  });

  factory ClinicalAssessment.fromJson(Map<String, dynamic> json) =>
      ClinicalAssessment(
        stage: json['stage'] as String,
        stageKey: json['stage_key'] as String? ?? 'Unknown',
        interpretation: json['interpretation'] as String,
        cdrScore: (json['cdr_score'] as num).toDouble(),
        mmseScore: (json['mmse_score'] as num).toDouble(),
        confidenceNote: json['confidence_note'] as String? ?? '',
      );
}

class PredictionResult {
  final String prediction;
  final double probability;
  final String riskLevel;
  final double aiConfidence;
  final List<FeatureImpact> topFeatures;
  final Map<String, double> stageProbabilities;
  final ClinicalAssessment? clinicalAssessment;
  final String? gradcamImageB64;
  final Map<String, dynamic> clinicalDataInput;

  const PredictionResult({
    required this.prediction,
    required this.probability,
    required this.riskLevel,
    required this.aiConfidence,
    required this.topFeatures,
    required this.stageProbabilities,
    this.clinicalAssessment,
    this.gradcamImageB64,
    this.clinicalDataInput = const {},
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    final features = (json['top_features'] as List)
        .map((e) => FeatureImpact.fromJson(e as Map<String, dynamic>))
        .toList();

    final stageProbs = (json['stage_probabilities'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, (v as num).toDouble()));

    return PredictionResult(
      prediction: json['prediction'] as String,
      probability: (json['probability'] as num).toDouble(),
      riskLevel: json['risk_level'] as String,
      aiConfidence: (json['ai_confidence'] as num).toDouble(),
      topFeatures: features,
      stageProbabilities: stageProbs,
      clinicalAssessment: json['clinical_assessment'] != null
          ? ClinicalAssessment.fromJson(
              json['clinical_assessment'] as Map<String, dynamic>)
          : null,
      gradcamImageB64: json['gradcam_image_b64'] as String?,
      clinicalDataInput: json['clinical_data_input'] as Map<String, dynamic>? ?? {},
    );
  }

  String get displayStage {
    if (clinicalAssessment != null && clinicalAssessment!.stage != 'Unknown') {
      return clinicalAssessment!.stage;
    }
    return prediction;
  }

  String get displayRiskLevel {
    if (clinicalAssessment != null && clinicalAssessment!.stage != 'Unknown') {
      final s = clinicalAssessment!.stage;
      if (s == 'Non Demented') return 'Low';
      if (s == 'Very Mild Demented') return 'Moderate';
      if (s == 'Mild Demented') return 'High';
      if (s == 'Moderate Demented') return 'Critical';
    }
    return riskLevel;
  }

  Map<String, double> get displayProbabilities {
    if (clinicalAssessment != null && clinicalAssessment!.stage != 'Unknown') {
      final map = <String, double>{};
      stageProbabilities.keys.forEach((k) {
        map[k] = (k == clinicalAssessment!.stage) ? 1.0 : 0.0;
      });
      return map;
    }
    return stageProbabilities;
  }


  Color get stageColor {
    final level = displayRiskLevel;
    switch (level) {
      case 'Low':
        return const Color(0xFF34D399);
      case 'Moderate':
        return const Color(0xFF4ECDC4);
      case 'High':
        return const Color(0xFFFBBF24);
      case 'Critical':
        return const Color(0xFFF87171);
      default:
        return const Color(0xFF4ECDC4);
    }
  }
}

