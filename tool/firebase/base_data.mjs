// Başlangıç verisi: birimler ve rol yetkileri. Uygulamadaki varsayılanlarla
// aynıdır (lib/providers/organization_store.dart ve access_control.dart).
// Belge kimlikleri lib/models/department.dart içindeki departmentSlug ile
// üretilen kimliklerdir.
export const departments = [
  { id: 'fen-isleri', name: 'Fen İşleri' },
  { id: 'elektrik-aydinlatma', name: 'Elektrik ve Aydınlatma' },
  { id: 'temizlik-isleri', name: 'Temizlik İşleri' },
  { id: 'su-kanalizasyon', name: 'Su ve Kanalizasyon' },
  { id: 'park-bahceler', name: 'Park ve Bahçeler' },
  { id: 'veteriner-isleri', name: 'Veteriner İşleri' },
  { id: 'cenaze-hizmetleri', name: 'Cenaze Hizmetleri' },
].map((department, index) => ({ ...department, order: index + 1 }));

export const rolePermissions = {
  systemAdmin: [
    'viewAllTickets', 'assignTickets', 'reviewTickets', 'viewStatistics',
    'manageUsers', 'manageRoles', 'manageDepartments',
  ],
  unitManager: ['viewDepartmentTickets', 'assignTickets', 'reviewTickets', 'viewStatistics'],
  fieldTeam: ['viewTeamTasks', 'workOnTasks'],
  citizen: ['createRequests', 'supportReports'],
  observer: ['viewAllTickets', 'viewStatistics'],
};
