import 'package:material_ui/material_ui.dart';

import '../../data/repositories/auth_local_repository.dart';
import '../../domain/entities/auth_user.dart';

/// Presentation controller managing Stocka login, signup, remember-me, and logout state.
class AuthController extends ChangeNotifier {
  AuthController(this._repository) {
    _currentUser = _repository.getActiveSession();
    _rememberMe = _repository.getRememberMe();
    _rememberedEmail = _repository.getRememberedEmail();
  }

  final AuthLocalRepository _repository;

  AuthUser? _currentUser;
  bool _rememberMe = true;
  String _rememberedEmail = '';
  bool _isBusy = false;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get rememberMe => _rememberMe;
  String get rememberedEmail => _rememberedEmail;
  bool get isBusy => _isBusy;

  void setRememberMe(bool value) {
    if (_rememberMe == value) return;
    _rememberMe = value;
    notifyListeners();
  }

  Future<AuthUser> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 320));
      final user = await _repository.signIn(
        email: email,
        rememberMe: rememberMe,
      );
      _currentUser = user;
      _rememberMe = rememberMe;
      _rememberedEmail = rememberMe ? user.email : '';
      return user;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      final user = await _repository.signIn(
        email: email,
        phone: phone,
        rememberMe: true,
        displayName: fullName,
      );
      _currentUser = user;
      _rememberMe = true;
      _rememberedEmail = user.email;
      return user;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _currentUser = null;
    notifyListeners();
  }
}
