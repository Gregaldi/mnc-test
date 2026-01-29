import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/storage_service.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/member_model.dart';

class MemberRepository {
  final DioClient _dioClient;
  final StorageService _storageService;

  MemberRepository(this._dioClient, this._storageService);

  Future<List<MemberModel>> getMembers() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        // Offline: Load from cache
        return _getMembersFromCache();
      }

      final response = await _dioClient.dio.get(ApiEndpoints.member);
      final data = response.data;
      log('Get Members Response: $data');
      List<dynamic> list;

      if (data is Map<String, dynamic> &&
          data.containsKey('data') &&
          data['data'] is List) {
        list = data['data'];
      } else if (data is List) {
        list = data;
      } else {
        list = [];
      }

      final members = list.map((e) => MemberModel.fromJson(e)).toList();

      // Cache members to Hive
      await _storageService
          .saveMembers(members.map((e) => e.toJson()).toList());

      return members;
    } catch (e) {
      // Fallback to cache on error
      return _getMembersFromCache();
    }
  }

  List<MemberModel> _getMembersFromCache() {
    final cachedMembers = _storageService.getMembers();
    if (cachedMembers != null && cachedMembers.isNotEmpty) {
      return cachedMembers.map((e) => MemberModel.fromJson(e)).toList();
    }
    return [];
  }

  List<MemberModel> getDraftMembers() {
    final drafts = _storageService.getOfflineQueue();
    return drafts.map((e) {
      // Map 'ktp_path' to 'ktp_url' for compatibility, but UI must handle local path
      final map = Map<String, dynamic>.from(e);
      if (map.containsKey('ktp_path')) {
        map['ktp_url'] = map['ktp_path'];
      }
      if (map.containsKey('ktp_path_secondary')) {
        map['ktp_url_secondary'] = map['ktp_path_secondary'];
      }
      return MemberModel.fromJson(map);
    }).toList();
  }

  Future<void> createMember(
      Map<String, String> fields, XFile? ktpFile, XFile? secondaryFile) async {
    final connectivityResult = await Connectivity().checkConnectivity();

    // 1. Image Compression
    File? compressedFile;
    if (ktpFile != null) {
      compressedFile = await _compressImage(File(ktpFile.path));
    }

    File? compressedSecondaryFile;
    if (secondaryFile != null) {
      compressedSecondaryFile = await _compressImage(File(secondaryFile.path));
    }

    if (connectivityResult == ConnectivityResult.none) {
      // 2. Offline Mode: Save to Queue
      final offlineData = Map<String, dynamic>.from(fields);
      if (compressedFile != null) {
        offlineData['ktp_path'] = compressedFile.path;
      }
      if (compressedSecondaryFile != null) {
        offlineData['ktp_path_secondary'] = compressedSecondaryFile.path;
      }
      await _storageService.addToOfflineQueue(offlineData);
      return; // Return success (saved locally)
    }

    // 3. Online Mode: Upload
    try {
      await _uploadMember(fields, compressedFile, compressedSecondaryFile);
    } catch (e) {
      debugPrint('Upload failed: $e');
      final message = e.toString().toLowerCase();

      // Jika error bukan karena masalah koneksi (misal: RLS, 400, 403, 500),
      // lempar error ke UI agar user tahu.
      // Jangan simpan ke draft jika datanya ditolak server (kecuali 500 mungkin, tapi 403/400 pasti gagal terus).
      bool isNetworkError = message.contains('socket') ||
          message.contains('connection') ||
          message.contains('timeout') ||
          message.contains('network');

      if (!isNetworkError) {
        rethrow;
      }

      // Fallback: If upload fails due to network, save to offline queue
      debugPrint('Network error, saving to draft: $e');
      final offlineData = Map<String, dynamic>.from(fields);
      if (compressedFile != null) {
        offlineData['ktp_path'] = compressedFile.path;
      }
      if (compressedSecondaryFile != null) {
        offlineData['ktp_path_secondary'] = compressedSecondaryFile.path;
      }
      await _storageService.addToOfflineQueue(offlineData);
    }
  }

  Future<void> saveToDraft(
      Map<String, String> fields, XFile? ktpFile, XFile? secondaryFile) async {
    // 1. Image Compression
    File? compressedFile;
    if (ktpFile != null) {
      compressedFile = await _compressImage(File(ktpFile.path));
    }

    File? compressedSecondaryFile;
    if (secondaryFile != null) {
      compressedSecondaryFile = await _compressImage(File(secondaryFile.path));
    }

    final offlineData = Map<String, dynamic>.from(fields);
    if (compressedFile != null) {
      offlineData['ktp_path'] = compressedFile.path;
    }
    if (compressedSecondaryFile != null) {
      offlineData['ktp_path_secondary'] = compressedSecondaryFile.path;
    }
    await _storageService.addToOfflineQueue(offlineData);
  }

  Future<void> _uploadMember(
      Map<String, String> fields, File? ktpFile, File? secondaryFile) async {
    try {
      final token = await _storageService.getToken();
      if (token == null) {
        throw Exception('User belum login atau sesi berakhir.');
      }
      log('Uploading Member with Token: ${token.substring(0, 10)}...');

      final formData = FormData.fromMap(fields);

      if (ktpFile != null) {
        log('Adding Primary KTP: ${ktpFile.path}');
        formData.files.add(MapEntry(
          'ktp_file',
          await MultipartFile.fromFile(ktpFile.path),
        ));
      }

      if (secondaryFile != null) {
        log('Adding Secondary KTP: ${secondaryFile.path}');
        formData.files.add(MapEntry(
          'ktp_file_secondary',
          await MultipartFile.fromFile(secondaryFile.path),
        ));
      }

      final response = await _dioClient.dio.post(
        ApiEndpoints.member,
        data: formData,
      );
      log('Upload Member Response: ${response.data}');
    } catch (e) {
      log('Upload Member Error: $e');
      throw _handleError(e);
    }
  }

  Future<File?> _compressImage(File file) async {
    final filePath = file.absolute.path;
    final lastIndex = filePath.lastIndexOf('.');
    if (lastIndex == -1) return file; // Return original if no extension

    final splitted = filePath.substring(0, (lastIndex));
    final extension = filePath.substring(lastIndex);
    final outPath = "${splitted}_out$extension";

    // Only compress supported types if needed, or just try generic compress
    if (extension.toLowerCase() == '.jpg' ||
        extension.toLowerCase() == '.jpeg' ||
        extension.toLowerCase() == '.png' ||
        extension.toLowerCase() == '.heic') {
      try {
        var result = await FlutterImageCompress.compressAndGetFile(
          file.absolute.path,
          outPath,
          quality: 70,
        );
        if (result != null) {
          return File(result.path);
        }
      } catch (e) {
        log('Compression failed: $e');
      }
    }

    return file; // Return original if compression fails or skipped
  }

  Future<int> syncOfflineMembers() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      throw Exception(
          'Tidak ada koneksi internet. Silakan cek sambungan Anda.');
    }

    final queue = _storageService.getOfflineQueue();
    int syncedCount = 0;

    if (queue.isEmpty) return 0;

    List<Map<String, dynamic>> failedItems = [];
    Exception? lastError;

    for (var item in queue) {
      try {
        final fields = Map<String, String>.from(item)
          ..remove('ktp_path')
          ..remove('ktp_path_secondary');

        File? ktpFile;
        if (item.containsKey('ktp_path') && item['ktp_path'] != null) {
          ktpFile = File(item['ktp_path']);
        }

        File? secondaryFile;
        if (item.containsKey('ktp_path_secondary') &&
            item['ktp_path_secondary'] != null) {
          secondaryFile = File(item['ktp_path_secondary']);
        }

        await _uploadMember(fields, ktpFile, secondaryFile);
        syncedCount++;
      } catch (e) {
        // If upload fails, keep it in queue
        failedItems.add(item);
        if (e is Exception) {
          lastError = e;
        } else {
          lastError = Exception(e.toString());
        }
      }
    }

    // Update queue with only failed items
    // In a real app, you might want to remove successful ones one by one
    // But clearing and re-adding failed ones is safer for now
    await _storageService.clearOfflineQueue();
    for (var item in failedItems) {
      await _storageService.addToOfflineQueue(item);
    }

    // Jika ada yang gagal, lempar error terakhir agar UI tahu ada masalah
    // (tapi tetap return count yang berhasil jika ada)
    if (failedItems.isNotEmpty && lastError != null) {
      // Jika sebagian berhasil, kita bisa throw error dengan info tambahan
      // atau biarkan UI handle via return value.
      // Sesuai request user: "munculkan errornya berupa snackbar jika api error"
      // Jika semua gagal, throw error.
      if (syncedCount == 0) {
        throw lastError;
      }
    }

    return syncedCount;
  }

  Exception _handleError(dynamic error) {
    log('Member Error: $error');
    if (error is DioException) {
      log('Dio Error Response: ${error.response?.data}');
      final data = error.response?.data;
      String message = error.message ?? 'Terjadi kesalahan jaringan';

      if (data is Map<String, dynamic>) {
        if (data.containsKey('message')) {
          message = data['message'];
        } else if (data.containsKey('error')) {
          message = data['error'];
        }
      }

      // Try to parse nested JSON error message if present
      // Example: failed to upload ... : {"statusCode":"403", ... "message":"..."}
      try {
        final regex = RegExp(r'\{.*"message":"(.*?)".*\}');
        final match = regex.firstMatch(message);
        if (match != null && match.groupCount >= 1) {
          final extracted = match.group(1);
          if (extracted != null) {
            message = extracted;
          }
        }
      } catch (e) {
        // Ignore regex error, use original message
      }

      // Return the actual message (cleaned up) instead of masking it
      return Exception(message);
    }
    return Exception(error.toString());
  }
}
