import 'package:firebase_auth/firebase_auth.dart';

import 'package:sehircep/core/app_failure.dart';

export 'package:sehircep/core/app_failure.dart';

/// Kimlik doğrulama işlemleri. Uygulama Firebase Authentication kullanır;
/// testler [instance] yerine internete bağlanmayan sahte bir servis koyar.
abstract class AuthService {
  static AuthService instance = FirebaseAuthService();

  /// Oturumu açık kullanıcının kimliği; oturum yoksa `null`.
  String? get currentUserId;

  /// Uygulama açılırken önceki oturumun geri yüklenmesini bekler ve oturumu
  /// açık kullanıcının kimliğini döner. Web'de bu işlem birkaç an sürer.
  Future<String?> restoreSession();

  /// Başarılı girişte kullanıcı kimliğini döner.
  Future<String> signIn({required String email, required String password});

  /// Yeni hesap açar ve oturumu açar; kullanıcı kimliğini döner.
  Future<String> register({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  /// Mevcut şifre doğrulandıktan sonra şifreyi değiştirir.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Kayıt yarıda kalırsa (profil belgesi yazılamazsa) açılan hesabı siler.
  Future<void> deleteCurrentAccount();

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  Future<String?> restoreSession() async {
    final user = _auth.currentUser ?? await _auth.authStateChanges().first;
    return user?.uid;
  }

  @override
  Future<String> signIn({required String email, required String password}) =>
      _guard(() async {
        final result = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return result.user!.uid;
      });

  @override
  Future<String> register({required String email, required String password}) =>
      _guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        return result.user!.uid;
      });

  @override
  Future<void> sendPasswordReset(String email) => _guard(() async {
    // Sıfırlama e-postası Türkçe şablonla gönderilir.
    await _auth.setLanguageCode('tr');
    await _auth.sendPasswordResetEmail(email: email);
  });

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _guard(() async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AppFailure(
        'Oturumunuz kapanmış. Lütfen yeniden giriş yapın.',
      );
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (_isWrongCredential(error.code)) {
        throw const AppFailure('Mevcut şifreniz hatalı.');
      }
      rethrow;
    }
    await user.updatePassword(newPassword);
  });

  @override
  Future<void> deleteCurrentAccount() async {
    await _auth.currentUser?.delete();
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static bool _isWrongCredential(String code) =>
      code == 'wrong-password' ||
      code == 'invalid-credential' ||
      code == 'user-not-found' ||
      code == 'invalid-login-credentials';

  /// Firebase hatalarını kullanıcıya gösterilecek Türkçe metne çevirir.
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppFailure {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AppFailure(messageFor(error.code));
    }
  }

  static String messageFor(String code) {
    if (_isWrongCredential(code)) return 'E-posta adresi veya şifre hatalı.';
    return switch (code) {
      'invalid-email' => 'Geçerli bir e-posta adresi girin.',
      'user-disabled' => 'Bu hesap kapatılmış. Sistem yöneticinizle görüşün.',
      'email-already-in-use' =>
        'Bu e-posta adresiyle kayıtlı bir hesap var. Giriş yapmayı deneyin.',
      'weak-password' =>
        'Şifre çok zayıf. Harf ve rakam içeren daha uzun bir şifre seçin.',
      'too-many-requests' =>
        'Çok sayıda deneme yapıldı. Lütfen biraz sonra tekrar deneyin.',
      'network-request-failed' => 'İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edip tekrar deneyin.',
      'requires-recent-login' =>
        'Güvenliğiniz için yeniden giriş yapıp tekrar deneyin.',
      _ => 'İşlem tamamlanamadı. Lütfen tekrar deneyin.',
    };
  }
}
