import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_data.dart';
import '../models/user.dart';
import 'google_auth_service.dart';

class AuthStore extends ChangeNotifier {
  AuthStore(this._prefs) {
    for (var index = 0; index < _users.length; index++) {
      final user = _users[index];
      final photo = _prefs.getString(_photoKey(user.email));
      if (photo != null) _users[index] = user.copyWith(photoUrl: photo);
    }
    final email = _prefs.getString('sessionEmail');
    if (email != null) {
      _current = _find(email);
      if (_current?.blocked ?? false) _current = null;
    }
  }

  final SharedPreferences _prefs;
  final List<AppUser> _users = MockData.users();
  AppUser? _current;
  static const demoOtp = '123456';

  List<AppUser> get users => List.unmodifiable(_users);
  List<AppUser> get customers => _users.where((u) => !u.isAdmin).toList();
  AppUser? get current => _current;
  bool get isLoggedIn => _current != null;

  AppUser? _find(String email) {
    final e = email.trim().toLowerCase();
    for (final u in _users) {
      if (u.email.toLowerCase() == e) return u;
    }
    return null;
  }

  /// Returns an error message, or null on success.
  String? login(String email, String password) {
    final u = _find(email);
    if (u == null || u.password != password) {
      return 'Incorrect email or password.';
    }
    if (u.password.isEmpty) return 'This account uses Google sign-in.';
    if (u.blocked) return 'This account has been suspended. Contact support.';
    _current = u;
    _prefs.setString('sessionEmail', u.email);
    notifyListeners();
    return null;
  }

  String? register(String name, String email, String phone, String password) {
    if (_find(email) != null) {
      return 'An account with this email already exists.';
    }
    final u = AppUser(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      password: password,
      createdAt: DateTime.now(),
    );
    _users.add(u);
    _current = u;
    _prefs.setString('sessionEmail', u.email);
    notifyListeners();
    return null;
  }

  /// Signs in (or creates) a customer from a verified Google account.
  /// Returns an error message, or null on success. [created] reports whether
  /// a new local profile was made.
  String? loginWithGoogle(
    GoogleAuthResult g, {
    void Function(bool created)? onDone,
  }) {
    final email = g.email;
    if (email == null || email.isEmpty) {
      return 'Google did not return an email address.';
    }
    var u = _find(email);
    var created = false;
    if (u == null) {
      u = AppUser(
        id: 'g-${g.id ?? DateTime.now().millisecondsSinceEpoch}',
        name: (g.name ?? email.split('@').first).trim(),
        email: email.trim(),
        password: '',
        createdAt: DateTime.now(),
        photoUrl: _prefs.getString(_photoKey(email)) ?? g.photoUrl,
        provider: 'google',
      );
      _users.add(u);
      created = true;
    } else {
      if (u.blocked) return 'This account has been suspended. Contact support.';
      if (u.isAdmin) {
        return 'Admin accounts must sign in with email and password.';
      }
      // refresh name/photo from Google but keep the local profile otherwise
      final i = _users.indexWhere((x) => x.id == u!.id);
      u = u.copyWith(
        name: u.name.isEmpty ? g.name : null,
        photoUrl: _prefs.getString(_photoKey(email)) ?? g.photoUrl,
      );
      _users[i] = u;
    }
    _current = u;
    _prefs.setString('sessionEmail', u.email);
    onDone?.call(created);
    notifyListeners();
    return null;
  }

  bool emailExists(String email) => _find(email) != null;

  void resetPassword(String email, String newPassword) {
    final u = _find(email);
    if (u == null) return;
    _replace(u.copyWith(password: newPassword));
  }

  void logout() {
    if (_current?.provider == 'google') GoogleAuthService.signOut();
    _current = null;
    _prefs.remove('sessionEmail');
    notifyListeners();
  }

  void _replace(AppUser u) {
    final i = _users.indexWhere((x) => x.id == u.id);
    if (i < 0) return;
    _users[i] = u;
    if (_current?.id == u.id) _current = u;
    notifyListeners();
  }

  void updateProfile({String? name, String? phone}) {
    final c = _current;
    if (c == null) return;
    _replace(c.copyWith(name: name, phone: phone));
  }

  static String _photoKey(String email) =>
      'profilePhoto:${email.toLowerCase()}';

  /// Persists only the current account's locally selected profile photo.
  Future<void> updateProfilePhoto(String? photo) async {
    final user = _current;
    if (user == null || user.blocked) throw StateError('Please sign in again.');
    if (photo != null && photo.isNotEmpty) {
      final uri = Uri.tryParse(photo);
      if (uri == null ||
          uri.scheme != 'data' ||
          !uri.data!.mimeType.startsWith('image/') ||
          uri.data!.contentAsBytes().length > 512 * 1024) {
        throw ArgumentError('Choose an image smaller than 512 KB.');
      }
    }
    if (!await _prefs.setString(_photoKey(user.email), photo ?? '')) {
      throw StateError('Could not save the profile photo.');
    }
    _replace(user.copyWith(photoUrl: photo ?? ''));
  }

  String? changePassword(String oldPw, String newPw) {
    final c = _current;
    if (c == null) return 'Not signed in.';
    if (c.password != oldPw) return 'Current password is incorrect.';
    _replace(c.copyWith(password: newPw));
    return null;
  }

  // ---- addresses
  void saveAddress(Address a) {
    final c = _current;
    if (c == null) return;
    var list = [...c.addresses];
    final i = list.indexWhere((x) => x.id == a.id);
    if (a.isDefault || list.isEmpty) {
      list = [for (final x in list) x.copyWith(isDefault: false)];
      a = a.copyWith(isDefault: true);
    }
    if (i >= 0) {
      list[i] = a;
    } else {
      list.add(a);
    }
    _replace(c.copyWith(addresses: list));
  }

  void deleteAddress(String id) {
    final c = _current;
    if (c == null) return;
    var list = c.addresses.where((a) => a.id != id).toList();
    if (list.isNotEmpty && !list.any((a) => a.isDefault)) {
      list[0] = list[0].copyWith(isDefault: true);
    }
    _replace(c.copyWith(addresses: list));
  }

  // ---- admin
  void setBlocked(String userId, bool blocked) {
    final u = _users.firstWhere((x) => x.id == userId);
    _replace(u.copyWith(blocked: blocked));
  }

  void deleteCustomer(String userId) {
    _users.removeWhere((u) => u.id == userId && !u.isAdmin);
    notifyListeners();
  }
}
