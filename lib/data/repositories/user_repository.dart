import '../datasources/user_api_datasource.dart';
import '../models/user_model.dart';
import 'package:flutter/foundation.dart';

abstract class UserRepository {
  Future<UserModel> getUserProfile();
  Future<UserModel> updateUserProfile(UserProfileModel profileUpdate);
}

class UserRepositoryImpl implements UserRepository {
  final UserApiDataSource _userApiDataSource;

  UserRepositoryImpl(this._userApiDataSource);

  @override
  Future<UserModel> getUserProfile() async {
    try {
      final userData = await _userApiDataSource.getUserProfile();
      return UserModel.fromJson(userData);
    } catch (e) {
      if (kDebugMode) print("[UserRepo] Error fetching profile: $e");
      rethrow;
    }
  }

  @override
  Future<UserModel> updateUserProfile(UserProfileModel profileUpdate) async {
    try {
      final profileUpdateData = profileUpdate.toJson();
      final updatedUserData = await _userApiDataSource.updateUserProfile(profileUpdateData);
      return UserModel.fromJson(updatedUserData);
    } catch (e) {
      if (kDebugMode) print("[UserRepo] Error updating profile: $e");
      rethrow;
    }
  }
}