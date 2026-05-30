import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/api_service.dart';
import '../result/result_screen.dart';
import '../result/prediction_model.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen>
    with SingleTickerProviderStateMixin {
  // ── Image ──────────────────────────────────────────────────────────────────
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // ── Tab controller (sections) ──────────────────────────────────────────────
  late final TabController _tabCtrl;

  // ── Form ───────────────────────────────────────────────────────────────────

  // Demographics/Clinical
  final _ageCtrl = TextEditingController();
  final _educationYearsCtrl = TextEditingController();
  int _gender = 0; // 0=Female 1=Male

  // Cognitive & Functional
  final _mmseCtrl = TextEditingController();
  final _cdrCtrl = TextEditingController();
  final _faqCtrl = TextEditingController(); // Functional Activities Questionnaire
  final _gdsCtrl = TextEditingController(); // Geriatric Depression Scale
  int _memoryComplaints = 0;
  int _behavioralProblems = 0;

  // Medical History
  int _familyHistory = 0;
  final _systolicBPCtrl = TextEditingController();
  final _diastolicBPCtrl = TextEditingController();
  int _diabetes = 0;
  int _smoking = 0;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    for (final c in [
      _ageCtrl, _educationYearsCtrl, _mmseCtrl, _cdrCtrl,
      _faqCtrl, _gdsCtrl, _systolicBPCtrl, _diastolicBPCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Image Picker ───────────────────────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 90);
    if (file != null) setState(() => _imageFile = file);
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: ClaraColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: ClaraColors.bgBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: ClaraColors.teal),
                title: const Text('Choose from Gallery',
                    style: TextStyle(color: ClaraColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined,
                    color: ClaraColors.teal),
                title: const Text('Take a Photo',
                    style: TextStyle(color: ClaraColors.textPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_imageFile == null) {
      _showError('Please upload an MRI scan image.');
      return;
    }
    if (_ageCtrl.text.trim().isEmpty) {
      _showError('Please enter Age.');
      return;
    }
    if (_mmseCtrl.text.trim().isEmpty) {
      _showError('Please enter MMSE score.');
      return;
    }
    if (_cdrCtrl.text.trim().isEmpty) {
      _showError('Please enter CDR score.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final clinical = <String, dynamic>{
        'Age': double.parse(_ageCtrl.text.trim()),
        'Gender': _gender,
        'EducationYears': double.parse(_educationYearsCtrl.text.trim().isEmpty ? '0' : _educationYearsCtrl.text.trim()),
        'MMSE': double.parse(_mmseCtrl.text.trim()),
        'CDR': double.parse(_cdrCtrl.text.trim()),
        'FAQ': double.parse(_faqCtrl.text.trim().isEmpty ? '0' : _faqCtrl.text.trim()),
        'GDS': double.parse(_gdsCtrl.text.trim().isEmpty ? '0' : _gdsCtrl.text.trim()),
        'MemoryComplaints': _memoryComplaints,
        'BehavioralProblems': _behavioralProblems,
        'FamilyHistory': _familyHistory,
        'SystolicBP': double.parse(_systolicBPCtrl.text.trim().isEmpty ? '0' : _systolicBPCtrl.text.trim()),
        'DiastolicBP': double.parse(_diastolicBPCtrl.text.trim().isEmpty ? '0' : _diastolicBPCtrl.text.trim()),
        'Diabetes': _diabetes,
        'Smoking': _smoking,
      };

      final result = await ApiService.predict(
        imageFile: _imageFile!,
        clinicalData: clinical,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(result: result, mriImage: _imageFile),
        ),
      );
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Unexpected error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ClaraColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Builders ───────────────────────────────────────────────────────────────

  Widget _field(
    String label,
    TextEditingController ctrl, {
    bool required = true,
    String? hint,
    TextInputType type = TextInputType.number,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: type,
        style: const TextStyle(color: ClaraColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
        ),
      ),
    );
  }

  Widget _toggle(String label, int value, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: ClaraColors.textSecondary, fontSize: 13)),
          Row(
            children: [
              _pill('No', value == 0, () => onChanged(0)),
              const SizedBox(width: 6),
              _pill('Yes', value == 1, () => onChanged(1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? ClaraColors.teal : ClaraColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: active ? ClaraColors.teal : ClaraColors.bgBorder),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? ClaraColors.bgDeep : ClaraColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _dropdown(
      String label, int value, Map<int, String> options, ValueChanged<int?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<int>(
        value: value,
        dropdownColor: ClaraColors.bgCard,
        style: const TextStyle(color: ClaraColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(labelText: label),
        items: options.entries
            .map((e) => DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: ClaraColors.teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: ClaraColors.teal, size: 16),
          ),
          const SizedBox(width: 10),
          Text(title,
              style: const TextStyle(
                  color: ClaraColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  // ── Tab pages ──────────────────────────────────────────────────────────────

  Widget _tabMRI() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('MRI Scan', Icons.image_search_outlined),
          GestureDetector(
            onTap: _showImagePicker,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: ClaraColors.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _imageFile != null
                      ? ClaraColors.teal.withOpacity(0.6)
                      : ClaraColors.bgBorder,
                  width: _imageFile != null ? 1.5 : 1,
                ),
              ),
              child: _imageFile == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: ClaraColors.teal.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.upload_file_outlined,
                               color: ClaraColors.teal, size: 32),
                        ),
                        const SizedBox(height: 14),
                        const Text('Tap to Upload MRI Scan',
                            style: TextStyle(
                                color: ClaraColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text('JPG · PNG  ·  Gallery or Camera',
                            style: TextStyle(
                                color: ClaraColors.textMuted, fontSize: 12)),
                      ],
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: kIsWeb
                              ? Image.network(
                                  _imageFile!.path,
                                  fit: BoxFit.cover,
                                )
                              : Image.file(
                                  File(_imageFile!.path),
                                  fit: BoxFit.cover,
                                ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: GestureDetector(
                            onTap: () => setState(() => _imageFile = null),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: ClaraColors.bgDeep.withOpacity(0.8),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          const _InfoBox(
            text:
                'Upload a brain MRI scan. The image will be processed by the '
                'ResNet18 CNN with Grad-CAM visualization output.',
          ),
        ],
      ),
    );
  }

Widget _tabClinical() {
  return SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Demographics', Icons.person_outline),
        _field('Age (years)', _ageCtrl, hint: 'e.g. 72'),
        _dropdown('Gender', _gender, {0: 'Female', 1: 'Male'},
            (v) => setState(() => _gender = v ?? 0)),
        _field('Education (Years)', _educationYearsCtrl, hint: 'e.g. 12'),
        
        _sectionHeader('Cognitive & Functional', Icons.psychology_outlined),
        _field('MMSE Score (0–30)', _mmseCtrl, hint: 'e.g. 24'),
        _field('CDR Score (0-3)', _cdrCtrl, hint: 'e.g. 0.5'),
        _field('Functional (FAQ 0-30)', _faqCtrl, hint: 'e.g. 6'),
        _field('Depression (GDS 0-15)', _gdsCtrl, hint: 'e.g. 2'),
        _toggle('Memory Complaints', _memoryComplaints,
            (v) => setState(() => _memoryComplaints = v)),
        _toggle('Behavioral Problems', _behavioralProblems,
            (v) => setState(() => _behavioralProblems = v)),

        _sectionHeader('Medical History', Icons.history_edu_outlined),
        _toggle('Family History of Dementia', _familyHistory,
            (v) => setState(() => _familyHistory = v)),
        Row(
          children: [
            Expanded(child: _field('Systolic BP', _systolicBPCtrl, hint: 'e.g. 120')),
            const SizedBox(width: 12),
            Expanded(child: _field('Diastolic BP', _diastolicBPCtrl, hint: 'e.g. 80')),
          ],
        ),
        _toggle('Diabetes Diagnosis', _diabetes,
            (v) => setState(() => _diabetes = v)),
        _toggle('Current Smoker', _smoking,
            (v) => setState(() => _smoking = v)),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final allReady = _imageFile != null;

    return Scaffold(
      backgroundColor: ClaraColors.bgDeep,
      appBar: AppBar(
        backgroundColor: ClaraColors.bgSurface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('New Analysis'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: ClaraColors.teal,
          unselectedLabelColor: ClaraColors.textMuted,
          indicatorColor: ClaraColors.teal,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'MRI Scan'),
            Tab(text: 'Clinical Data'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _tabMRI(),
                _tabClinical(),
              ],
            ),
          ),
          
          // Bottom CTA
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: ClaraColors.bgSurface,
              border: const Border(
                  top: BorderSide(color: ClaraColors.bgBorder)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ClaraColors.teal,
                      foregroundColor: ClaraColors.bgDeep,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: ClaraColors.bgDeep,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.biotech_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('Run AI Analysis',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15)),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info Box ──────────────────────────────────────────────────────────────────

class _InfoBox extends StatelessWidget {
  final String text;
  const _InfoBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClaraColors.info.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ClaraColors.info.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline,
              color: ClaraColors.info, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: ClaraColors.textSecondary,
                    fontSize: 12,
                    height: 1.5)),
          ),
        ],
      ),
    );
  }
}