import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';

class DoctorProfile {
  final String name;
  final String id;
  final String specialization;
  final String hospital;

  const DoctorProfile({
    required this.name,
    required this.id,
    required this.specialization,
    required this.hospital,
  });
}

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  DoctorProfile? _profile;

  bool get isLoggedIn => _isLoggedIn;
  DoctorProfile? get profile => _profile;
  String get doctorName => _profile?.name ?? 'Doctor';

  AuthProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (_isLoggedIn) {
      _profile = DoctorProfile(
        name: prefs.getString('doctorName') ?? 'Doctor',
        id: prefs.getString('doctorId') ?? '',
        specialization: prefs.getString('specialization') ?? 'Neurology',
        hospital: prefs.getString('hospital') ?? 'Medical Center',
      );
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final data = body['data'];
        
        _isLoggedIn = true;
        _profile = DoctorProfile(
          name: data['name'],
          id: data['email'], // Using email as ID for demo
          specialization: data['specialization'],
          hospital: data['hospital'],
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('doctorName', _profile!.name);
        await prefs.setString('doctorId', _profile!.id);
        await prefs.setString('specialization', _profile!.specialization);
        await prefs.setString('hospital', _profile!.hospital);

        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Login error: $e');
    }
    return false;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String specialization = 'Neurology',
    String hospital = 'Medical Center',
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'specialization': specialization,
          'hospital': hospital,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Registration error: $e');
      return false;
    }
  }


  Future<void> logout() async {
    _isLoggedIn = false;
    _profile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
