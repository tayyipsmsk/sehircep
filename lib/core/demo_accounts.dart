import 'package:sehircep/models/app_user.dart';

/// Giriş ekranındaki hızlı demo düğmelerinin ortak şifresi.
///
/// Demo hesaplar Firebase'de `tool/firebase` betiğiyle bu şifreyle açılır.
/// Depo herkese açık olduğundan bu şifre gizli değildir: demo hesapların
/// yapabilecekleri Firestore güvenlik kurallarıyla sınırlıdır.
const demoAccountPassword = 'SehirCep.Demo26';

/// Demo hesaplar; kimlikleri Firebase'deki hesaplarla aynıdır. Giriş
/// ekranındaki düğmeler adlarını buradan alır, testler de bu listeyle başlar.
/// Proje tamamlanınca demo hesaplar ve düğmeler kaldırılacaktır.
const demoAccounts = <AppUser>[
  AppUser(
    id: 'u-admin',
    name: 'Murat A.',
    email: 'admin@demo.com',
    role: UserRole.systemAdmin,
  ),
  AppUser(
    id: 'u-unit-fen',
    name: 'Zeynep D.',
    email: 'yonetici@demo.com',
    role: UserRole.unitManager,
    department: 'Fen İşleri',
  ),
  AppUser(
    id: 'u-unit-elektrik',
    name: 'Hakan Y.',
    email: 'elektrik.yonetici@demo.com',
    role: UserRole.unitManager,
    department: 'Elektrik ve Aydınlatma',
  ),
  AppUser(
    id: 'u-field-fen',
    name: 'Emre K.',
    email: 'usta@demo.com',
    role: UserRole.fieldTeam,
    department: 'Fen İşleri',
  ),
  AppUser(
    id: 'u-field-elektrik',
    name: 'Ali V.',
    email: 'elektrik.usta@demo.com',
    role: UserRole.fieldTeam,
    department: 'Elektrik ve Aydınlatma',
  ),
  AppUser(
    id: 'u-observer',
    name: 'Selin T.',
    email: 'gozlemci@demo.com',
    role: UserRole.observer,
  ),
  AppUser(
    id: 'u-citizen',
    name: 'Ayşe Y.',
    email: 'vatandas@demo.com',
    role: UserRole.citizen,
  ),
];

/// E-postası verilen demo hesap; yoksa `null`.
AppUser? demoAccountByEmail(String email) {
  for (final account in demoAccounts) {
    if (account.email == email) return account;
  }
  return null;
}
