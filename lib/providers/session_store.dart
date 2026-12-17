import 'package:flutter/foundation.dart';

import 'package:kentbag/models/app_user.dart';

/// Uygulamadaki oturum: giriş yapmış kullanıcı ya da misafir.
///
/// Misafir; duyuru, ulaşım, harita gibi herkese açık bilgileri görebilir,
/// ancak bildirim, talep, destek ve kişisel ekranlar için giriş yapmalıdır.
class SessionStore extends ChangeNotifier {
  SessionStore._();
  static final instance = SessionStore._();

  AppUser? _user;

  AppUser? get user => _user;
  bool get isGuest => _user == null;

  void signIn(AppUser user) {
    _user = user;
    notifyListeners();
  }

  /// Personel listesinde olmayan e-postayla giriş ya da yeni kayıt:
  /// vatandaş hesabı olarak oturum açılır.
  void signInCitizen({required String email, String? name}) => signIn(
    AppUser(
      id: 'citizen-$email',
      name: (name == null || name.trim().isEmpty)
          ? _nameFromEmail(email)
          : name.trim(),
      email: email,
      role: UserRole.citizen,
    ),
  );

  void continueAsGuest() => signOut();

  void signOut() {
    _user = null;
    notifyListeners();
  }

  static String _nameFromEmail(String email) {
    final local = email.split('@').first;
    if (local.isEmpty) return 'Vatandaş';
    return local[0].toUpperCase() + local.substring(1);
  }
}

/// Ad soyadın baş harfi; avatar ve menü başlığında kullanılır.
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '?';
  return parts.first[0].toUpperCase();
}
