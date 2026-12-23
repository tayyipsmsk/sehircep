// Örnek arıza bildirimleri. Harita ve paneller boş görünmesin diye
// kullanılır; kimlikleri `demo-` ile başlar, böylece proje tesliminde tek
// komutla silinebilir (seed_demo_reports.mjs --sil).

// Bildirimlerin çevresine yerleştirildiği nokta; lib/core/theme/app_brand.dart
// içindeki mapCenter ile aynıdır.
export const mapCenter = { latitude: 39.9208, longitude: 32.8541 };

// north / east: merkeze göre metre. support: destekçi ya da beğeni sayısı.
export const demoReports = [
  // Açık
  { id: 'demo-r01', category: 'yol-kaldirim', title: 'Kırık kaldırım taşı', address: 'Atatürk Caddesi No: 28', north: 260, east: -340, status: 'received', support: 9, hoursAgo: 5, note: 'Yaya geçidinin hemen yanında, yürürken takılıyoruz.' },
  { id: 'demo-r02', category: 'yol-kaldirim', title: 'Yol çukuru', address: 'Cumhuriyet Mahallesi, Lale Sokak', north: -420, east: -610, status: 'received', support: 4, hoursAgo: 20, owner: 'u-citizen', note: 'Yağmurdan sonra çukur büyüdü.' },
  { id: 'demo-r03', category: 'cop-temizlik', title: 'Taşan konteyner', address: 'Çınar Sokak No: 7', north: -650, east: 180, status: 'received', support: 6, hoursAgo: 27 },
  { id: 'demo-r04', category: 'park-bahce', title: 'Kırık bank', address: 'Güven Parkı', north: -190, east: 720, status: 'received', support: 2, hoursAgo: 46 },
  { id: 'demo-r05', category: 'su-kanal', title: 'Açık rögar kapağı', address: 'Yıldız Sokak No: 14', north: 700, east: -90, status: 'received', support: 11, hoursAgo: 3 },
  { id: 'demo-r06', category: 'aydinlatma', title: 'Aydınlatma arızası', address: 'Papatya Sokak', north: 480, east: 560, status: 'received', support: 1, hoursAgo: 60 },
  // İnceleniyor
  { id: 'demo-r07', category: 'aydinlatma', title: 'Sokak lambası çalışmıyor', address: 'Atatürk Caddesi No: 41', north: 120, east: 210, status: 'inProgress', support: 14, hoursAgo: 74, owner: 'u-citizen', note: 'Üç gecedir sokak tamamen karanlık.' },
  { id: 'demo-r08', category: 'yol-kaldirim', title: 'Çökmüş kaldırım', address: 'İnönü Caddesi No: 90', north: -90, east: -820, status: 'assigned', support: 5, hoursAgo: 52 },
  { id: 'demo-r09', category: 'su-kanal', title: 'Su borusu arızası', address: 'Merkez Mahallesi, Dere Sokak', north: 390, east: -720, status: 'inProgress', support: 8, hoursAgo: 30 },
  { id: 'demo-r10', category: 'yol-kaldirim', title: 'Yol onarımı', address: 'Bahçe Caddesi No: 12', north: -760, east: -300, status: 'awaitingApproval', support: 7, hoursAgo: 96, staffNote: 'Çukur sıcak asfaltla dolduruldu, yol trafiğe açıldı.' },
  { id: 'demo-r11', category: 'sokak-hayvani', title: 'Yaralı köpek', address: 'Güven Mahallesi, Okul Sokak', north: 610, east: 260, status: 'assigned', support: 6, hoursAgo: 8 },
  // Çözüldü
  { id: 'demo-r12', category: 'aydinlatma', title: 'Sönmüş sokak lambası', address: 'Bahçe Caddesi No: 33', north: -330, east: 330, status: 'completed', support: 24, hoursAgo: 190, staffNote: 'Arızalı armatür LED ile değiştirildi.' },
  { id: 'demo-r13', category: 'cop-temizlik', title: 'Konteyner temizliği', address: 'Cumhuriyet Mahallesi, Gül Sokak', north: -560, east: -720, status: 'completed', support: 8, hoursAgo: 260, owner: 'u-citizen', staffNote: 'Konteyner ve çevresi yıkanıp ilaçlandı.' },
  { id: 'demo-r14', category: 'park-bahce', title: 'Kırık oyun grubu', address: 'Merkez Park', north: 240, east: 880, status: 'completed', support: 12, hoursAgo: 330, staffNote: 'Kırık salıncak yenilendi, zemin düzeltildi.' },
  { id: 'demo-r15', category: 'yol-kaldirim', title: 'Bozuk rampa', address: 'Yıldız Sokak No: 2', north: 840, east: -420, status: 'completed', support: 10, hoursAgo: 410, staffNote: 'Engelli rampası yeniden yapıldı.' },
];

// Durumuna gelene kadar geçtiği adımlar ve bildirimden kaç saat sonra olduğu.
const steps = {
  received: ['received'],
  assigned: ['received', 'assigned'],
  inProgress: ['received', 'assigned', 'started'],
  awaitingApproval: ['received', 'assigned', 'started', 'submitted'],
  completed: ['received', 'assigned', 'started', 'submitted', 'approved'],
};
// Her adımı yapan demo hesap; biriminde demo personel yoksa Sistem Yöneticisi.
const managers = { 'fen-isleri': 'u-unit-fen', 'elektrik-aydinlatma': 'u-unit-elektrik' };
const crews = { 'fen-isleri': 'u-field-fen', 'elektrik-aydinlatma': 'u-field-elektrik' };

// Bildirimin ve işlem geçmişinin belgeleri: { reports, activities }.
export function demoReportDocuments(report, category, { now, geoPoint }) {
  const { id, status, hoursAgo } = report;
  const ownerId = report.owner ?? 'demo-vatandas';
  const createdAt = new Date(now.getTime() - hoursAgo * 3600_000);
  const names = steps[status];
  // Adımlar bildirim ile şimdi arasına eşit aralıkla yayılır.
  const timeOf = (index) => new Date(createdAt.getTime() + (index * hoursAgo * 3600_000) / (names.length + 1));
  const activities = names.map((type, index) => ({
    id: `${id}-${type}`,
    ticketId: id,
    type,
    departmentId: category.departmentId,
    actorId: type === 'received' ? ownerId
      : ['assigned', 'approved'].includes(type) ? managers[category.departmentId] ?? 'u-admin'
      : crews[category.departmentId] ?? 'u-admin',
    note: type === 'submitted' ? report.staffNote : '',
    createdAt: timeOf(index),
  }));
  const last = activities.at(-1);
  const completed = status === 'completed';
  return {
    activities,
    report: {
      ownerId,
      categoryId: category.id,
      category: category.name,
      title: report.title,
      address: report.address,
      location: geoPoint(
        mapCenter.latitude + report.north / 111_320,
        mapCenter.longitude + report.east / (111_320 * Math.cos((mapCenter.latitude * Math.PI) / 180)),
      ),
      note: report.note ?? '',
      status,
      departmentId: category.departmentId,
      supportCount: completed ? 0 : report.support,
      likeCount: completed ? report.support : 0,
      hasPhoto: false,
      hasAfterPhoto: false,
      resolutionNote: completed ? report.staffNote : '',
      previousReportTitle: null,
      lastActivityId: last.id,
      createdAt,
      updatedAt: last.createdAt,
      completedAt: completed ? last.createdAt : null,
    },
  };
}
