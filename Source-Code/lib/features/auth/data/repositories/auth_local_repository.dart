import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/auth_user.dart';

/// Offline-first session persistence for Stocka login preferences.
/// Stores only email and remember-me preference (never plaintext passwords).
class AuthLocalRepository {
  AuthLocalRepository(this._prefs);

  final SharedPreferences _prefs;

  bool getRememberMe() => _prefs.getBool(AppConstants.rememberMeKey) ?? true;

  String getRememberedEmail() =>
      _prefs.getString(AppConstants.rememberedEmailKey) ?? '';

  AuthUser? getActiveSession() {
    final remember = getRememberMe();
    if (!remember) return null;
    final email = _prefs.getString(AppConstants.activeUserEmailKey);
    if (email == null || email.isEmpty) return null;
    return AuthUser(
      email: email,
      displayName: _nameFromEmail(email),
    );
  }

  Future<AuthUser> signIn({
    required String email,
    required bool rememberMe,
    String? displayName,
  }) async {
    final normalized = email.trim().toLowerCase();
    await _prefs.setBool(AppConstants.rememberMeKey, rememberMe);
    if (rememberMe) {
      await _prefs.setString(AppConstants.rememberedEmailKey, normalized);
      await _prefs.setString(AppConstants.activeUserEmailKey, normalized);
    } else {
      await _prefs.remove(AppConstants.rememberedEmailKey);
      await _prefs.remove(AppConstants.activeUserEmailKey);
    }

    return AuthUser(
      email: normalized,
      displayName: (displayName != null && displayName.trim().isNotEmpty)
          ? displayName.trim()
          : _nameFromEmail(normalized),
    );
  }

  Future<void> signOut() async {
    await _prefs.remove(AppConstants.activeUserEmailKey);
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first;
    final parts = local.split(RegExp(r'[._-]+')).where((s) => s.isNotEmpty);
    if (parts.isEmpty) return 'Stocka User';
    return parts
        .map((p) => p[0].toUpperCase() + (p.length > 1 ? p.substring(1) : ''))
        .join(' ');
  }
}
