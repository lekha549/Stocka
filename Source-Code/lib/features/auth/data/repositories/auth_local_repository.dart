import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/auth_user.dart';

/// Offline-first session persistence for Stocka login and registration.
/// Stores only profile metadata and remember-me preference (never plaintext passwords).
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
    final savedName = _prefs.getString(AppConstants.activeUserNameKey);
    final savedPhone = _prefs.getString(AppConstants.activeUserPhoneKey) ?? '';
    return AuthUser(
      email: email,
      displayName: (savedName != null && savedName.isNotEmpty)
          ? savedName
          : _nameFromEmail(email),
      phone: savedPhone,
    );
  }

  Future<AuthUser> signIn({
    required String email,
    required bool rememberMe,
    String? displayName,
    String phone = '',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final resolvedName =
        (displayName != null && displayName.trim().isNotEmpty)
            ? displayName.trim()
            : _nameFromEmail(normalizedEmail);
    final normalizedPhone = phone.trim();

    await _prefs.setBool(AppConstants.rememberMeKey, rememberMe);
    if (rememberMe) {
      await _prefs.setString(AppConstants.rememberedEmailKey, normalizedEmail);
      await _prefs.setString(AppConstants.activeUserEmailKey, normalizedEmail);
      await _prefs.setString(AppConstants.activeUserNameKey, resolvedName);
      if (normalizedPhone.isNotEmpty) {
        await _prefs.setString(AppConstants.activeUserPhoneKey, normalizedPhone);
      } else {
        await _prefs.remove(AppConstants.activeUserPhoneKey);
      }
    } else {
      await _prefs.remove(AppConstants.rememberedEmailKey);
      await _prefs.remove(AppConstants.activeUserEmailKey);
      await _prefs.remove(AppConstants.activeUserNameKey);
      await _prefs.remove(AppConstants.activeUserPhoneKey);
    }

    return AuthUser(
      email: normalizedEmail,
      displayName: resolvedName,
      phone: normalizedPhone,
    );
  }

  Future<void> signOut() async {
    await _prefs.remove(AppConstants.activeUserEmailKey);
    await _prefs.remove(AppConstants.activeUserNameKey);
    await _prefs.remove(AppConstants.activeUserPhoneKey);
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
