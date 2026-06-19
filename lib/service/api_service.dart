import 'package:dio/dio.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:language_translator_app/models/language.dart';
import 'package:language_translator_app/service/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/language_model.dart';
import '../profile_screen/model/profile.dart';

class ApiService {

  final Dio _dio = Dio(
    BaseOptions(

      // https://language-backend-f9qf.onrender.com/api/subscriptions/verify
      baseUrl:'https://api.mothertonguetranslator.com/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      validateStatus: (status) => status != null && status < 600,
    ),
  )..interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
    error: true,
  ));


  final StorageService _storage = Get.find<StorageService>();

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

  Future<Response> resetPassword(String email) async {
    try {

      return await _dio.post('/auth/forgot-password', data: {
        'email': email,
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
      final response = await _dio.post("/auth/signup", data: data);
      print("SIGNUP STATUS: ${response.statusCode}");
      print("SIGNUP BODY: ${response.data}");
      return response;
    } on DioException catch (e) {
      print("STATUS CODE: ${e.response?.statusCode}");
      print("ERROR BODY: ${e.response?.data}");
      rethrow; // rethrow so the controller can handle it
    }
  }

  /// verify Subscription
  Future<Response> verifySubscription(Map<String,dynamic> data) async {
    try {

      final response = await _dio.post("/subscriptions/verify",data: data);
      print("SIGNUP STATUS: ${response.statusCode}");
      print("SIGNUP BODY: ${response.data}");

      return response;
    } on DioException catch (e) {
      print("STATUS CODE: ${e.response?.statusCode}");
      print("ERROR BODY: ${e.response?.data}");
      rethrow;
    }
  }

}