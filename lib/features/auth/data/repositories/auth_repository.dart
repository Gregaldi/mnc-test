import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/storage_service.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/user_model.dart';

class AuthRepository {
  final DioClient _dioClient;
  final StorageService _storageService;

  AuthRepository(this._dioClient, this._storageService);

  Future<void> login(String email, String password) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
        options: Options(
          extra: {'requiresAuth': false},
        ),
      );

      // Assuming standard response format: { "data": { "token": "..." } } or { "token": "..." }
      // We'll check both for robustness
      final data = response.data;
      log('Login Response: $data');
      String? token;

      if (data is Map<String, dynamic>) {
        if (data.containsKey('token')) {
          token = data['token'];
        } else if (data.containsKey('data') &&
            data['data'] is Map &&
            data['data'].containsKey('token')) {
          token = data['data']['token'];
        }
      }

      if (token != null) {
        await _storageService.saveToken(token);
      } else {
        throw Exception('Token not found in login response');
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> register(String email, String password, String fullName,
      String phoneNumber) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.register,
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
          'phone_number': phoneNumber,
        },
        options: Options(
          extra: {'requiresAuth': false},
        ),
      );

      final data = response.data;
      String? token;
      log('Register Response: $data');

      if (data is Map<String, dynamic>) {
        if (data.containsKey('token')) {
          token = data['token'];
        } else if (data.containsKey('data') &&
            data['data'] is Map &&
            data['data'].containsKey('token')) {
          token = data['data']['token'];
        }
      }

      if (token != null) {
        await _storageService.saveToken(token);
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.profile);
      // Assuming response data is the user object or wrapped in 'data'
      final data = response.data;
      log('Get Profile Response: $data');
      UserModel user;
      if (data.containsKey('data')) {
        user = UserModel.fromJson(data['data']);
      } else {
        user = UserModel.fromJson(data);
      }

      await _storageService.saveUser(user.toJson());
      return user;
    } catch (e) {
      final cached = _storageService.getUser();
      if (cached != null) {
        return UserModel.fromJson(cached);
      }
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    await _storageService.clearToken();
  }

  Exception _handleError(dynamic error) {
    log('Auth Error: $error');
    if (error is DioException) {
      log('Dio Error Response: ${error.response?.data}');
      return Exception(error.response?.data['message'] ?? error.message);
    }
    return Exception(error.toString());
  }
}
