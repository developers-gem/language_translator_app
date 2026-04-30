import 'package:dio/dio.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:language_translator_app/models/language.dart';
import 'package:language_translator_app/service/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/language_model.dart';
import '../profile_screen/model/profile.dart';

class ApiService {
  // final StorageService _storage;


  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://language-backend-f9qf.onrender.com/api',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Accept': 'application/json'},
  ));

  final StorageService _storage = Get.find<StorageService>();

  // final StorageService _storage = Get.find<StorageService>();
  // ApiService(this._storage);

  Future<Response> login(String email, String password) async {
    try {

      return await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

    } on DioException catch (e) {
      throw e.response?.data['message'] ?? "Connection Error";
    }
  }

  Future<List<LanguageModel>> fetchLanguages() async {
    try {


      final res = await _dio.get("/languages");
      // Shortest mapping logic
      return (res.data as List).map((l) => LanguageModel.fromJson(l)).toList();
    } catch (e) {
      print("API Error: $e");
      return [];
    }
  }

  Future<Profile?> fetchProfile() async {
    try {
     String? token= await _storage.getAuthToken();

      final res = await _dio.get(
        "/auth/profile",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        ),
      );
     print("DEBUG: Status Code: ${res.statusCode}");
     print("DEBUG: API Response Body: ${res.data}");
     return Profile.fromJson(res.data);
    } catch (e) {
      print("Profile Error: $e");
      return null;
    }
  }



  Future<Response> signUp(Map<String, dynamic> data) async {
    try {
      return await _dio.post('/auth/signup', data: data);
    } on DioException catch (e) {
      // Extract error message from server response
      throw e.response?.data['message'] ?? "Registration failed. Please try again.";
    }
  }
}