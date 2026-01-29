import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String _authBoxName = 'auth_box';
  static const String _memberBoxName = 'member_box';
  static const String _tokenKey = 'jwt_token';
  static const String _membersKey = 'members_list';
  static const String _offlineQueueKey = 'offline_queue';

  late Box _authBox;
  late Box _memberBox;

  Future<void> init() async {
    _authBox = await Hive.openBox(_authBoxName);
    _memberBox = await Hive.openBox(_memberBoxName);
  }

  // Auth Token
  Future<void> saveToken(String token) async {
    await _authBox.put(_tokenKey, token);
  }

  Future<String?> getToken() async {
    return _authBox.get(_tokenKey);
  }

  Future<void> clearToken() async {
    await _authBox.delete(_tokenKey);
    await _authBox.delete('cached_user');
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    await _authBox.put('cached_user', user);
  }

  Map<String, dynamic>? getUser() {
    final data = _authBox.get('cached_user');
    if (data != null) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  // Member Caching
  Future<void> saveMembers(List<Map<String, dynamic>> members) async {
    await _memberBox.put(_membersKey, members);
  }

  List<Map<String, dynamic>>? getMembers() {
    final data = _memberBox.get(_membersKey);
    if (data != null && data is List) {
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return null;
  }

  // Offline Queue
  Future<void> addToOfflineQueue(Map<String, dynamic> data) async {
    final List<dynamic> currentQueue =
        _memberBox.get(_offlineQueueKey, defaultValue: []);
    currentQueue.add(data);
    await _memberBox.put(_offlineQueueKey, currentQueue);
  }

  List<Map<String, dynamic>> getOfflineQueue() {
    final data = _memberBox.get(_offlineQueueKey);
    if (data != null && data is List) {
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  Future<void> clearOfflineQueue() async {
    await _memberBox.delete(_offlineQueueKey);
  }
  
  Future<void> removeFromOfflineQueue(int index) async {
     final List<dynamic> currentQueue = _memberBox.get(_offlineQueueKey, defaultValue: []);
     if (index >= 0 && index < currentQueue.length) {
       currentQueue.removeAt(index);
       await _memberBox.put(_offlineQueueKey, currentQueue);
     }
  }
}
