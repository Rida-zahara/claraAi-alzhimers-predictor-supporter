import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/clara_card.dart';
import '../auth/auth_provider.dart';
import '../auth/login_screen.dart';
import '../upload/upload_screen.dart';
import '../explain/explain_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.profile;

    return Scaffold(
      backgroundColor: ClaraColors.bgDeep,
      appBar: AppBar(
        backgroundColor: ClaraColors.bgSurface,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Image.asset('assets/images/logo.png',
                      fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Clara',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ClaraColors.textPrimary),
                  ),
                  TextSpan(
                    text: 'AI',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ClaraColors.teal),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _handleLogout(context, auth),
            icon: const Icon(Icons.logout, color: ClaraColors.textMuted, size: 20),
            tooltip: 'Sign Out',
          ),
          // Doctor avatar
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 4),
            child: GestureDetector(
              onTap: () => _showProfileSheet(context, auth),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: ClaraColors.teal.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: ClaraColors.teal.withOpacity(0.3), width: 1),
                ),
                child: Center(
                  child: Text(
                    _initials(profile?.name ?? ''),

                    style: const TextStyle(
                      color: ClaraColors.teal,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),

            // Greeting
            Text(
              'Good ${_greeting()},',
              style: const TextStyle(
                  color: ClaraColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              profile?.name ?? 'Doctor',
              style: const TextStyle(
                color: ClaraColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${profile?.specialization ?? ''} · ${profile?.hospital ?? ''}',
              style: const TextStyle(
                  color: ClaraColors.textMuted, fontSize: 12),
            ),

            const SizedBox(height: 24),

            // Hero CTA card
            _AnalysisHeroCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UploadScreen()),
              ),
            ),

            const SizedBox(height: 16),

            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExplainScreen()),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: ClaraColors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ClaraColors.teal.withOpacity(0.5)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.insights, color: ClaraColors.teal),
                    SizedBox(width: 8),
                    Text(
                      'Explore Dataset Insights & Explainability',
                      style: TextStyle(
                        color: ClaraColors.teal,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Stats row
            const Row(
              children: [
                Expanded(
                    child: _StatTile(
                        value: '97.3%',
                        label: 'Model Accuracy',
                        icon: Icons.analytics_outlined,
                        color: ClaraColors.teal)),
                SizedBox(width: 12),
                Expanded(
                    child: _StatTile(
                        value: '<2s',
                        label: 'Avg. Analysis Time',
                        icon: Icons.bolt_outlined,
                        color: ClaraColors.info)),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                    child: _StatTile(
                        value: '4',
                        label: 'Disease Stages',
                        icon: Icons.layers_outlined,
                        color: ClaraColors.warning)),
                SizedBox(width: 12),
                Expanded(
                    child: _StatTile(
                        value: 'SHAP',
                        label: 'Explainable AI',
                        icon: Icons.psychology_outlined,
                        color: ClaraColors.success)),
              ],
            ),

            const SizedBox(height: 28),

            // Section: Disease stages
            const _SectionHeader(title: 'Alzheimer\'s Staging Guide'),
            const SizedBox(height: 12),

            ..._stageGuide.map((s) => _StageCard(info: s)),

            const SizedBox(height: 28),

            // Section: About
            const _SectionHeader(title: 'About ClaraAI'),
            const SizedBox(height: 12),
            const _AboutCard(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }

  /// Safely extract up to 2 initials from a name string.
  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'DR';
    final first = parts.first[0];
    final second = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';
    return '$first$second'.toUpperCase();
  }

  Future<void> _handleLogout(BuildContext context, AuthProvider auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ClaraColors.bgCard,
        title: const Text('Sign Out', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(color: ClaraColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: ClaraColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out', style: TextStyle(color: ClaraColors.danger)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await auth.logout();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    }
  }

  void _showProfileSheet(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ClaraColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: ClaraColors.bgBorder,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: ClaraColors.teal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _initials(auth.profile?.name ?? ''),

                  style: const TextStyle(
                      color: ClaraColors.teal,
                      fontWeight: FontWeight.w800,
                      fontSize: 20),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(auth.doctorName,
                style: const TextStyle(
                    color: ClaraColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 17)),
            Text(auth.profile?.specialization ?? '',
                style: const TextStyle(
                    color: ClaraColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 24),
            TextButton.icon(
              icon: const Icon(Icons.logout, color: ClaraColors.danger),
              label: const Text('Sign Out',
                  style: TextStyle(color: ClaraColors.danger)),
              onPressed: () async {
                Navigator.pop(context);
                await auth.logout();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _AnalysisHeroCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AnalysisHeroCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1B2B6B), Color(0xFF0F1E4A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: ClaraColors.teal.withOpacity(0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: ClaraColors.navy.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ClaraColors.teal.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.biotech_outlined,
                      color: ClaraColors.teal, size: 24),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ClaraColors.teal.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('AI-Powered',
                      style: TextStyle(
                          color: ClaraColors.teal,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Start MRI Analysis',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Upload an MRI scan and clinical data to receive AI-powered Alzheimer\'s staging with SHAP explainability.',
              style: TextStyle(
                  color: Colors.white54, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 18),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: ClaraColors.teal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.upload_file_outlined,
                      color: ClaraColors.bgDeep, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Begin Analysis',
                    style: TextStyle(
                      color: ClaraColors.bgDeep,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const _StatTile(
      {required this.value,
      required this.label,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClaraColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClaraColors.bgBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      color: ClaraColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
              Text(label,
                  style: const TextStyle(
                      color: ClaraColors.textMuted, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: ClaraColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// ── Stage guide data ──
const _stageGuide = [
  _StageInfo(
    stage: 'Non Demented',
    description:
        'Normal cognitive function. No significant memory or cognitive impairment detected.',
    color: ClaraColors.riskLow,
    icon: Icons.check_circle_outline,
    cdr: 'CDR 0',
  ),
  _StageInfo(
    stage: 'Very Mild Demented',
    description:
        'Subtle cognitive decline. Slight forgetfulness, primarily in personal events.',
    color: ClaraColors.riskModerate,
    icon: Icons.info_outline,
    cdr: 'CDR 0.5',
  ),
  _StageInfo(
    stage: 'Mild Demented',
    description:
        'Noticeable memory problems with moderate impact on daily activities.',
    color: ClaraColors.riskHigh,
    icon: Icons.warning_amber_outlined,
    cdr: 'CDR 1',
  ),
  _StageInfo(
    stage: 'Moderate Demented',
    description:
        'Significant cognitive impairment. Requires assistance for daily tasks.',
    color: ClaraColors.riskCritical,
    icon: Icons.dangerous_outlined,
    cdr: 'CDR 2',
  ),
];

class _StageInfo {
  final String stage;
  final String description;
  final Color color;
  final IconData icon;
  final String cdr;
  const _StageInfo({
    required this.stage,
    required this.description,
    required this.color,
    required this.icon,
    required this.cdr,
  });
}

class _StageCard extends StatelessWidget {
  final _StageInfo info;
  const _StageCard({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClaraColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClaraColors.bgBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: info.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(info.icon, color: info.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(info.stage,
                        style: const TextStyle(
                            color: ClaraColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: info.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(info.cdr,
                          style: TextStyle(
                              color: info.color,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(info.description,
                    style: const TextStyle(
                        color: ClaraColors.textSecondary, fontSize: 11, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return ClaraCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration:
                    const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: ClipOval(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Image.asset('assets/images/logo.png',
                        fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ClaraAI',
                      style: TextStyle(
                          color: ClaraColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  Text('Clinical Decision Support System',
                      style: TextStyle(
                          color: ClaraColors.textMuted, fontSize: 10)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'ClaraAI is an advanced multimodal deep learning system designed to assist neurologists and clinicians in the early detection and staging of Alzheimer\'s disease.\n\n'
            'It combines Convolutional Neural Networks (ResNet18) for MRI feature extraction with a Multi-Layer Perceptron for clinical data analysis. A Fusion Model integrates both modalities to deliver a final diagnosis stage, while SHAP (SHapley Additive exPlanations) provides transparent, interpretable feature contributions for every prediction.\n\n'
            'ClaraAI is designed as a clinical decision support tool — results should always be verified by a qualified neurologist.',
            style: TextStyle(
                color: ClaraColors.textSecondary, fontSize: 12, height: 1.6),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TechChip(label: 'ResNet18'),
              _TechChip(label: 'MLP Fusion'),
              _TechChip(label: 'SHAP XAI'),
              _TechChip(label: 'FastAPI'),
              _TechChip(label: 'Flutter'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TechChip extends StatelessWidget {
  final String label;
  const _TechChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ClaraColors.teal.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ClaraColors.teal.withOpacity(0.2)),
      ),
      child: Text(label,
          style: const TextStyle(
              color: ClaraColors.teal, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}
