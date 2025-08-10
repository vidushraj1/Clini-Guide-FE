import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus {
  uninitialized,
  authenticating,
  deleting,
  authenticated,
  unauthenticated
}

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;

  AuthProvider(this._authRepository) {
    _checkInitialAuthStatus();
  }

  AuthStatus _authStatus = AuthStatus.uninitialized;
  AuthStatus get authStatus => _authStatus;

  UserModel? _user;
  UserModel? get user => _user;
  String? _token;
  String? get token => _token;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> _checkInitialAuthStatus() async {
    if (_authStatus != AuthStatus.uninitialized) return;
    _setState(AuthStatus.authenticating);
    if (kDebugMode) print("[AuthProvider] Checking initial authentication status...");
    try {
      final storedToken = await _authRepository.getToken();
      final storedUserId = await _authRepository.getUserId();
      final storedRole = await _authRepository.getUserRole();

      if (storedToken != null && storedUserId != null && storedRole != null) {
        _token = storedToken;
        _user = UserModel(id: storedUserId, email: 'Loading...', role: storedRole);
        _setState(AuthStatus.authenticated);
        if (kDebugMode) print("[AuthProvider] Initial check: User authenticated (Token found). ID: $storedUserId, Role: $storedRole");
      } else {
        _setState(AuthStatus.unauthenticated);
        if (kDebugMode) print("[AuthProvider] Initial check: No valid token/user data found.");
      }
    } catch (e) {
      print("[AuthProvider] Error during initial auth status check: $e");
      _clearStateOnError();
      _setState(AuthStatus.unauthenticated);
    }
  }

  void _updateUserAndToken(AuthResult result) {
    _user = result.user;
    _token = result.token;
    _errorMessage = null;
    _setState(AuthStatus.authenticated);
  }

  void _clearStateOnError() {
    _user = null;
    _token = null;
  }

  void _handleAuthError(dynamic e, AuthStatus errorStatus) {
    _errorMessage = e is Exception ? e.toString().replaceFirst("Exception: ", "") : e.toString();
    _clearStateOnError();
    _setState(errorStatus);
    if (kDebugMode) print("[AuthProvider] Authentication error: $_errorMessage");
  }

  void _setState(AuthStatus newStatus) {
    if (_authStatus != newStatus) {
      if (kDebugMode) print("[AuthProvider] State changed: $_authStatus -> $newStatus");
      _authStatus = newStatus;
      notifyListeners();
    }
    else if ((newStatus == AuthStatus.unauthenticated || newStatus == AuthStatus.deleting) && _errorMessage != null){
      notifyListeners();
    }
  }


  Future<bool> login(String email, String password) async {
    if (_authStatus == AuthStatus.authenticating || _authStatus == AuthStatus.deleting) return false;
    _setState(AuthStatus.authenticating);
    _errorMessage = null;
    try {
      final result = await _authRepository.login(email, password);
      _updateUserAndToken(result);
      if (kDebugMode) print("[AuthProvider] Login successful for ${result.user.email}.");
      return true;
    } catch (e) {
      _handleAuthError(e, AuthStatus.unauthenticated);
      return false;
    }
  }

  Future<bool> register(String email, String password, String role, Map<String, dynamic>? profileData) async {
    if (_authStatus == AuthStatus.authenticating || _authStatus == AuthStatus.deleting) return false;
    _setState(AuthStatus.authenticating);
    _errorMessage = null;
    try {
      final result = await _authRepository.register(email, password, role, profileData);
      _updateUserAndToken(result);
      if (kDebugMode) print("[AuthProvider] Registration successful for ${result.user.email}.");
      return true;
    } catch (e) {
      _handleAuthError(e, AuthStatus.unauthenticated);
      return false;
    }
  }

  Future<void> logout() async {
    if (_authStatus == AuthStatus.unauthenticated || _authStatus == AuthStatus.uninitialized) return;
    if (kDebugMode) print("[AuthProvider] Initiating logout...");
    try {
      await _authRepository.logout();
    } catch (e) {
      print("[AuthProvider] Error clearing stored auth data during logout: $e");
    } finally {
      _user = null;
      _token = null;
      _errorMessage = null;
      _setState(AuthStatus.unauthenticated);
      if (kDebugMode) print("[AuthProvider] Logout complete. State set to unauthenticated.");
    }
  }

  void updateUserState(UserModel updatedUser) {
    if (_authStatus == AuthStatus.authenticated && _user != updatedUser) {
      _user = updatedUser;
      notifyListeners();
      if (kDebugMode) print("[AuthProvider] AuthProvider user state updated with new data for ${_user?.email}.");
    }
  }

  Future<bool> deleteAccount() async {
    if (_authStatus != AuthStatus.authenticated) {
      _errorMessage = "Cannot delete account: User is not authenticated.";
      notifyListeners();
      return false;
    }
    if (_authStatus == AuthStatus.deleting || _authStatus == AuthStatus.authenticating){
      if (kDebugMode) print("[AuthProvider] Skipping deleteAccount: Already in progress ($_authStatus).");
      return false;
    }

    _setState(AuthStatus.deleting);
    _errorMessage = null;
    if (kDebugMode) print("[AuthProvider] Attempting to delete account for user ${_user?.email}...");

    try {
      await _authRepository.deleteAccount();
      if (kDebugMode) print("[AuthProvider] Account deletion API call successful.");
      await logout();
      return true;
    } catch (e) {
      if (kDebugMode) print("[AuthProvider] Account deletion failed: $e");
      _handleAuthError(e, AuthStatus.authenticated);
      return false;
    }
  }
}