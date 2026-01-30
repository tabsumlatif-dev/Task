import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';


abstract class SecureStorageDataSource {
  Future<void> saveAuthToken(String token);
  Future<String?> getAuthToken();
  Future<void> deleteAuthToken();

  Future<void> saveUserId(int userId);
  Future<int?> getUserId();
  Future<void> deleteUserId();

  Future<void> clearAll();
}

class SecureStorageDataSourceImpl implements SecureStorageDataSource {
  SecureStorageDataSourceImpl(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<void> saveAuthToken(String token) async {
    try {
      await _storage.write(key: AppConstants.authTokenKey, value: token);
    } catch (e) {
      throw CacheException(message: 'Failed to save auth token: $e');
    }
  }

  @override
  Future<String?> getAuthToken() async {
    try {
      return await _storage.read(key: AppConstants.authTokenKey);
    } catch (e) {
      throw CacheException(message: 'Failed to get auth token: $e');
    }
  }

  @override
  Future<void> deleteAuthToken() async {
    try {
      await _storage.delete(key: AppConstants.authTokenKey);
    } catch (e) {
      throw CacheException(message: 'Failed to delete auth token: $e');
    }
  }

  @override
  Future<void> saveUserId(int userId) async {
    try {
      await _storage.write(
        key: AppConstants.userIdKey,
        value: userId.toString(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to save user id: $e');
    }
  }

  @override
  Future<int?> getUserId() async {
    try {
      final value = await _storage.read(key: AppConstants.userIdKey);
      return value != null ? int.tryParse(value) : null;
    } catch (e) {
      throw CacheException(message: 'Failed to get user id: $e');
    }
  }

  @override
  Future<void> deleteUserId() async {
    try {
      await _storage.delete(key: AppConstants.userIdKey);
    } catch (e) {
      throw CacheException(message: 'Failed to delete user id: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw CacheException(message: 'Failed to clear secure storage: $e');
    }
  }
}
