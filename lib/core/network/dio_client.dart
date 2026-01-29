import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_endpoints.dart';
import '../storage/storage_service.dart';

class DioClient {
  final Dio _dio;
  final StorageService _storageService;

  DioClient(this._storageService)
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiEndpoints.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            responseType: ResponseType.json,
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Skip token if requiresAuth is explicitly false
          if (options.extra['requiresAuth'] == false) {
            log('Request (No Auth): ${options.method} ${options.uri}');
            log('Headers: ${options.headers}');
            log('Data: ${options.data}');
            return handler.next(options);
          }

          final token = await _storageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          log('Request: ${options.method} ${options.uri}');
          log('Headers: ${options.headers}');
          log('Data: ${options.data}');
          return handler.next(options);
        },
        onError: (error, handler) {
          // TODO: Add global error handling (e.g. session expiry)
          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;
}
