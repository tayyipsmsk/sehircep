// P-5.2 – Birimler, rol yetkileri, kategoriler

// Başlangıç verisi: birimler, rol yetkileri ve arıza kategorileri. Birimler ve
// yetkiler uygulamadaki varsayılanlarla aynıdır
// (lib/providers/organization_store.dart ve access_control.dart).
// Belge kimlikleri lib/models/department.dart içindeki departmentSlug ile
// üretilen kimliklerdir.
export const departments = [
  { id: 'fen-isleri', name: 'Fen İşleri' },
  { id: 'elektrik-aydinlatma', name: 'Elektrik ve Aydınlatma' },
  { id: 'temizlik-isleri', name: 'Temizlik İşleri' },
  { id: 'su-kanalizasyon', name: 'Su ve Kanalizasyon' },
  { id: 'park-bahceler', name: 'Park ve Bahçeler' },
  { id: 'veteriner-isleri', name: 'Veteriner İşleri' },
].map((department, index) => ({ ...department, order: index + 1 }));

export const rolePermissions = {
  systemAdmin: [
    'viewAllTickets', 'assignTickets', 'reviewTickets', 'viewStatistics',
    'manageUsers', 'manageRoles', 'manageDepartments', 'manageNotices',
  ],
  unitManager: ['viewDepartmentTickets', 'assignTickets', 'reviewTickets', 'viewStatistics'],
  fieldTeam: ['viewTeamTasks', 'workOnTasks'],
  citizen: ['createRequests', 'supportReports'],
  observer: ['viewAllTickets', 'viewStatistics'],
};

// Kategorideki bildirimler departmentId birimine iletilir. Simgeler
// lib/widgets/report_category_icon.dart içinde kimliğe göre seçilir.
export const reportCategories = [
  { id: 'yol-kaldirim', name: 'Yol & Kaldırım', description: 'Çukur, kırık kaldırım', departmentId: 'fen-isleri' },
  { id: 'aydinlatma', name: 'Aydınlatma', description: 'Yanmayan sokak lambası', departmentId: 'elektrik-aydinlatma' },
  { id: 'cop-temizlik', name: 'Çöp & Temizlik', description: 'Taşan konteyner', departmentId: 'temizlik-isleri' },
  { id: 'su-kanal', name: 'Su & Kanal', description: 'Su kaçağı, tıkalı rögar', departmentId: 'su-kanalizasyon' },
  { id: 'park-bahce', name: 'Park & Bahçe', description: 'Kırık bank, ağaç bakımı', departmentId: 'park-bahceler' },
  { id: 'sokak-hayvani', name: 'Sokak Hayvanı', description: 'Yaralı veya hasta hayvan', departmentId: 'veteriner-isleri' },
].map((category, index) => ({ ...category, order: index + 1 }));
