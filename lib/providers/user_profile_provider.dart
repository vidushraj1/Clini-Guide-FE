import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/repositories/user_repository.dart';
import 'auth_provider.dart';

enum ProfileState {
  initial,
  loading,
  loaded,
  error
}

class UserProfileProvider with ChangeNotifier {
  final UserRepository _userRepository;
  final AuthProvider _authProvider;

  ProfileState _state = ProfileState.initial;
  ProfileState get state => _state;
  UserModel? _userModel;
  UserProfileModel? get profile => _userModel?.profile;
  UserModel? get userModel => _userModel;


  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserProfileProvider(this._userRepository, this._authProvider) {
    _authProvider.addListener(_onAuthStateChanged);
    _fetchProfileIfNeeded();
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    if (kDebugMode) print("[UserProfileProvider] Auth state changed: ${_authProvider.authStatus}");
    if (_authProvider.authStatus == AuthStatus.authenticated) {
      _fetchProfileIfNeeded();
    }
    else if (_authProvider.authStatus == AuthStatus.unauthenticated) {
      _clearProfile();
    }
  }

  void _fetchProfileIfNeeded() {
    if (_authProvider.authStatus == AuthStatus.authenticated && _userModel == null && _state != ProfileState.loading) {
      if (kDebugMode) print("[UserProfileProvider] Fetching profile as it's missing and user is authenticated.");
      fetchUserProfile();
    } else if (_authProvider.authStatus == AuthStatus.authenticated && _userModel != null){
      if (kDebugMode) print("[UserProfileProvider] Profile already loaded, skipping initial fetch.");
    }
  }

  void _clearProfile() {
    if (_userModel != null || _state != ProfileState.initial) {
      _userModel = null;
      _state = ProfileState.initial;
      _errorMessage = null;
      notifyListeners();
      if (kDebugMode) print("[UserProfileProvider] Cleared profile data due to auth state change.");
    }
  }

  void _setState(ProfileState newState) {
    if (_state != newState) {
      if (kDebugMode) print("[UserProfileProvider] State changing: $_state -> $newState");
      _state = newState;
      notifyListeners();
    }
    else if (newState == ProfileState.error && _errorMessage != null) {
      notifyListeners();
    }
  }

  void _handleError(String message, {ProfileState targetErrorState = ProfileState.error}) {
    _errorMessage = message.replaceFirst("Exception: ", "");
    _state = targetErrorState;
    notifyListeners();
  }

  Future<void> fetchUserProfile() async {
    if (_state == ProfileState.loading) {
      if (kDebugMode) print("[UserProfileProvider] Skipping fetchUserProfile: Already loading.");
      return;
    }
    if (_authProvider.authStatus != AuthStatus.authenticated) {
      if (kDebugMode) print("[UserProfileProvider] Skipping fetchUserProfile: User not authenticated.");
      _clearProfile();
      return;
    }

    _setState(ProfileState.loading);
    _errorMessage = null;
    if (kDebugMode) print("[UserProfileProvider] Fetching user profile...");
    try {
      final fetchedUser = await _userRepository.getUserProfile();
      _userModel = fetchedUser;
      _authProvider.updateUserState(fetchedUser);
      _setState(ProfileState.loaded);
      if (kDebugMode) print("[UserProfileProvider] Profile fetched successfully for ${_userModel?.email}.");
    } catch (e) {
      if (kDebugMode) print("[UserProfileProvider] Error fetching profile: $e");
      _handleError("Failed to load profile: ${e.toString().replaceFirst("Exception: ", "")}");
    }
  }

  Future<bool> updateUserProfile(UserProfileModel updatedProfileData) async {
    if (_state == ProfileState.loading) {
      if (kDebugMode) print("[UserProfileProvider] Skipping updateUserProfile: Already loading.");
      return false;
    }
    if (_authProvider.authStatus != AuthStatus.authenticated || _userModel == null) {
      if (kDebugMode) print("[UserProfileProvider] Skipping updateUserProfile: User not authenticated or profile not loaded.");
      return false;
    }

    _setState(ProfileState.loading);
    _errorMessage = null;
    if (kDebugMode) print("[UserProfileProvider] Attempting to update profile...");
    try {
      final updatedUser = await _userRepository.updateUserProfile(updatedProfileData);
      _userModel = updatedUser;
      _authProvider.updateUserState(updatedUser);
      _setState(ProfileState.loaded);
      if (kDebugMode) print("[UserProfileProvider] Profile updated successfully for ${_userModel?.email}.");
      return true;
    } catch (e) {
      if (kDebugMode) print("[UserProfileProvider] Error updating profile: $e");
      _handleError("Failed to update profile: ${e.toString().replaceFirst("Exception: ", "")}");
      _setState(ProfileState.loaded);
      return false;
    }
  }
}