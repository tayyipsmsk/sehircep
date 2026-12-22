// Demo hesaplar. Uygulamadaki OrganizationStore listesiyle aynı kimlikleri
// kullanır; giriş ekranındaki hızlı demo düğmeleri bu hesaplarla açılır.
// Şifre lib/core/demo_accounts.dart içindeki demoAccountPassword ile aynıdır.
export const demoPassword = 'SehirCep.Demo26';

export const demoUsers = [
  { uid: 'u-admin', name: 'Murat A.', email: 'admin@demo.com', role: 'systemAdmin', departmentId: null },
  { uid: 'u-unit-fen', name: 'Zeynep D.', email: 'yonetici@demo.com', role: 'unitManager', departmentId: 'fen-isleri' },
  { uid: 'u-unit-elektrik', name: 'Hakan Y.', email: 'elektrik.yonetici@demo.com', role: 'unitManager', departmentId: 'elektrik-aydinlatma' },
  { uid: 'u-field-fen', name: 'Emre K.', email: 'usta@demo.com', role: 'fieldTeam', departmentId: 'fen-isleri' },
  { uid: 'u-field-elektrik', name: 'Ali V.', email: 'elektrik.usta@demo.com', role: 'fieldTeam', departmentId: 'elektrik-aydinlatma' },
  { uid: 'u-observer', name: 'Selin T.', email: 'gozlemci@demo.com', role: 'observer', departmentId: null },
  { uid: 'u-citizen', name: 'Ayşe Y.', email: 'vatandas@demo.com', role: 'citizen', departmentId: null },
];
