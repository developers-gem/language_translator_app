import 'package:dio/dio.dart';

class ApiProvider {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://your-api-url.com/api', // Replace with your URL
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<Response> signUp(Map<String, dynamic> data) async {
    try {
      return await _dio.post('/register', data: data);
    } on DioException catch (e) {
      // Re-throw the error to be caught in the controller
      throw e.response?.data['message'] ?? "Something went wrong";
    }
  }
  Future<Response> login(String email, String password) async {
    try {
      return await _dio.post('/login', data: {
        'email': email,
        'password': password,
      });
    } on DioException catch (e) {
      // Return the error response to the controller
      throw e.response?.data['message'] ?? "Connection Error";
    }
  }
}