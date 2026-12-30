// P-3.1 – Kullanıcı, rol ve yetki

/// Uygulamadaki kullanıcı rolleri. `roles` koleksiyonunun belge kimlikleri bu
/// adlarla aynıdır.
enum UserRole {
  systemAdmin(
    'Sistem Yöneticisi',
    'Kullanıcı, rol ve birim yönetimi; tüm talepler',
  ),
  unitManager(
    'Birim Yöneticisi',
    'Yalnızca kendi biriminin taleplerini yönetir',
  ),
  fieldTeam('Saha Ekibi', 'Yalnızca kendi ekibine atanan görevleri yürütür'),
  citizen('Vatandaş', 'Talep oluşturur, destekler, kendi kayıtlarını görür'),
  observer('Gözlemci', 'Rapor ve istatistikleri okur, değişiklik yapamaz');

  const UserRole(this.label, this.description);
  final String label;
  final String description;

  /// Bu roldeki kullanıcının bir birime/ekibe bağlı olması zorunludur.
  bool get needsDepartment =>
      this == UserRole.unitManager || this == UserRole.fieldTeam;
}

/// İşlem bazında yetkiler. Ekranlar ve [OperationsStore] yalnızca bu listeye
/// bakarak karar verir; rol adlarına göre dağınık kontrol yapılmaz.
enum Permission {
  viewAllTickets('Tüm talepleri görüntüleme', 'Talepler'),
  viewDepartmentTickets('Kendi biriminin taleplerini görüntüleme', 'Talepler'),
  viewTeamTasks('Kendi ekibine atanan görevleri görüntüleme', 'Talepler'),
  assignTickets('Talebi ekibe atama', 'Talepler'),
  reviewTickets('Tamamlanmayı onaylama / ekibe geri gönderme', 'Talepler'),
  workOnTasks('Görevi başlatma / onaya gönderme', 'Talepler'),
  createRequests('Arıza ve vefat bildirimi yapma', 'Vatandaş işlemleri'),
  supportReports('Bildirimi destekleme', 'Vatandaş işlemleri'),
  viewStatistics('Operasyon özeti ve istatistikleri görüntüleme', 'Raporlama'),
  manageUsers('Kullanıcı yönetimi', 'Yönetim'),
  manageRoles('Rol ve yetki yönetimi', 'Yönetim'),
  manageDepartments('Birim ve ekip yönetimi', 'Yönetim'),
  manageNotices('Cenaze duyurularını kaldırma', 'Yönetim');

  const Permission(this.label, this.group);
  final String label;
  final String group;
}
