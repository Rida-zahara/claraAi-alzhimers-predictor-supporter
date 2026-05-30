import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/clara_card.dart';

class ExplainScreen extends StatefulWidget {
  const ExplainScreen({super.key});

  @override
  State<ExplainScreen> createState() => _ExplainScreenState();
}

class _ExplainScreenState extends State<ExplainScreen> {
  bool _isLoading = true;
  String? _error;
  List<dynamic> _samples = [];

  @override
  void initState() {
    super.initState();
    _fetchInsights();
  }

  Future<void> _fetchInsights() async {
    try {
      final res = await http.get(Uri.parse(ApiConstants.explainSamples));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        setState(() {
          _samples = decoded['data'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load insights. Config error.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error connecting to server:\n$e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClaraColors.bgDeep,
      appBar: AppBar(
        title: const Text('Dataset & AI Insights'),
        backgroundColor: ClaraColors.bgSurface,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!,
              style: const TextStyle(color: ClaraColors.danger),
              textAlign: TextAlign.center),
        ),
      );
    }
    if (_samples.isEmpty) {
      return const Center(
        child: Text('No insights available in the dataset.',
            style: TextStyle(color: ClaraColors.textMuted)),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _samples.length,
      separatorBuilder: (_, __) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final item = _samples[index];
        return _InsightCard(sample: item);
      },
    );
  }
}

class _InsightCard extends StatelessWidget {
  final dynamic sample;
  const _InsightCard({required this.sample});

  @override
  Widget build(BuildContext context) {
    final patient = sample['patient_info'] ?? {};
    final shap = (sample['top_shap_features'] as List?) ?? [];
    
    return ClaraCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sample #${sample['id']}',
                style: const TextStyle(
                    color: ClaraColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ClaraColors.teal.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    if (patient['MemoryComplaints'] == "Yes")
                      _MiniPill(label: 'MEM', color: Colors.orange),
                    if (patient['BehaviorProblems'] == "Yes")
                      _MiniPill(label: 'BEH', color: Colors.redAccent),
                    const SizedBox(width: 4),
                    Text(
                      patient['Diagnosis'] ?? 'Unknown',
                      style: const TextStyle(
                          color: ClaraColors.teal,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Age: ${patient['Age']} | Gender: ${patient['Gender']} | MMSE: ${patient['MMSE']} | CDR: ${patient['CDR']} | Edu: ${patient['Education']}y',
            style: const TextStyle(color: ClaraColors.textSecondary, fontSize: 13),
          ),
          if (patient['ObservationNotes'] != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ClaraColors.bgDeep.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ClaraColors.bgBorder.withOpacity(0.5)),
              ),
              child: Text(
                'Observation: ${patient['ObservationNotes']}',
                style: const TextStyle(
                  color: ClaraColors.teal,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildImage(
                    label: 'Original MRI',
                    base64Str: sample['original_image_b64']),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildImage(
                    label: 'GradCAM Heatmap',
                    base64Str: sample['gradcam_image_b64']),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (shap.isNotEmpty) ...[
            const Text(
              'Top SHAP Features (Impact on Prediction)',
              style: TextStyle(
                  color: ClaraColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...shap.map((f) => _buildShapFeature(f)).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildImage({required String label, required String? base64Str}) {
    return Column(
      children: [
        Text(label,
            style:
                const TextStyle(color: ClaraColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: ClaraColors.navy.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ClaraColors.bgBorder),
          ),
          child: base64Str != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    base64Decode(base64Str),
                    fit: BoxFit.cover,
                  ),
                )
              : const Center(
                  child: Icon(Icons.image_not_supported_outlined,
                      color: ClaraColors.textMuted)),
        ),
      ],
    );
  }

  Widget _buildShapFeature(dynamic feature) {
    final impact = (feature['impact'] as num).toDouble();
    final isPos = feature['direction'] == 'positive';
    final color = isPos ? ClaraColors.teal : ClaraColors.danger;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              feature['feature'],
              style:
                  const TextStyle(color: ClaraColors.textSecondary, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              Icon(
                  isPos
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: color,
                  size: 14),
              const SizedBox(width: 4),
              Text(
                impact.toStringAsFixed(3),
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          )
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  final String label;
  final Color color;
  const _MiniPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }
}
