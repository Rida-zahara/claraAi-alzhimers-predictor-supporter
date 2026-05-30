import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/api_constants.dart';
import '../../features/result/prediction_model.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: ApiConstants.timeout,
      receiveTimeout: ApiConstants.timeout,
      headers: {'Accept': 'application/json'},
    ),
  );

  static Future<PredictionResult> predict({
    required XFile imageFile,
    required Map<String, dynamic> clinicalData,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final formData = FormData.fromMap({
        'mri_image': MultipartFile.fromBytes(
          bytes,
          filename: imageFile.name,
        ),
        'clinical_data': jsonEncode(clinicalData),
      });

      final response = await _dio.post(
        ApiConstants.predict,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200) {
        return PredictionResult.fromJson(response.data);
      }
      throw ApiException(
          'Server returned ${response.statusCode}', response.statusCode);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw ApiException(
            'Cannot connect to backend. Is the server running?', 0);
      }
      throw ApiException(
          e.message ?? 'Network error', e.response?.statusCode);
    }
  }

  static Future<bool> checkHealth() async {
    try {
      final r = await _dio.get(ApiConstants.health);
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
