// Ana sayfadaki halkaların örnek durumları. Yer ve kurumlar kurgudur; kimlikleri
// `ornek-durum-` ile başlar ve örnek bildirimlerle birlikte tek komutla silinir
// (seed_demo_reports.mjs --sil).
//
// Gerçek kurulumda kesintiler (`outage` su, `power` elektrik), yol çalışması
// (`roadwork`) ve acil toplanma yeri (`assembly`) `city_stories` koleksiyonuna aynı alanlarla eklenir. Durum paylaşıldıktan 1 gün sonra
// kendiliğinden kalkar; daha kısa ya da uzun sürecekse `expiresAt` yazılır.
const detail = (label, value) => ({ label, value });
const place = (name, address, latitude, longitude) => ({ name, address, latitude, longitude });

const outage = {
  id: 'ornek-durum-kesinti',
  hoursAgo: 1,
  channel: 'outage',
  headline: 'Örnek Mahalle’de su kesintisi',
  description: 'Ana hattaki arıza nedeniyle su verilemiyor. Ekipler onarıma başladı.',
  details: [detail('Mahalle', 'Örnek Mahalle'), detail('Saat', 'Yaklaşık 3 saat sürecek'), detail('Sebep', 'Ana hat arızası')],
};

const powerCut = {
  id: 'ornek-durum-elektrik',
  hoursAgo: 2,
  channel: 'power',
  headline: 'Demo Mahallesi’nde elektrik kesintisi',
  description: 'Trafo bakımı nedeniyle elektrik verilemiyor. Bakım bitince kendiliğinden gelecek.',
  details: [detail('Mahalle', 'Demo Mahallesi'), detail('Saat', 'Yaklaşık 2 saat sürecek'), detail('Sebep', 'Planlı trafo bakımı')],
};

const roadwork = {
  id: 'ornek-durum-yol',
  hoursAgo: 3,
  channel: 'roadwork',
  headline: 'Örnek Cadde’de asfalt yenileniyor',
  description: 'Caddenin bir şeridi trafiğe kapalı. Çalışma boyunca diğer yolu kullanabilirsiniz.',
  details: [detail('Yer', 'Örnek Cadde, Kent Meydanı girişi'), detail('Saat', 'Gün boyu sürecek'), detail('Alternatif Yol', 'Demo Caddesi')],
};

const emergency = {
  id: 'ornek-durum-toplanma',
  hoursAgo: 0,
  channel: 'assembly',
  headline: 'Deneme: Acil toplanma alanları açıldı',
  description: 'Bu bir denemedir. Acil durumda gidilecek yerler burada bildirilir.',
  // Uzaklık ve yol tarifi `location` ile gösterilir; konumsuz yer listenin
  // sonunda, yol tarifi düğmesi olmadan görünür.
  places: [
    place('Örnek Park', 'Örnek Mahalle, Örnek Sokak', 39.9372, 32.8497),
    place('Örnek Meydan', 'Merkez Mahallesi, Örnek Cadde', 39.9203, 32.8541),
    place('Demo Parkı', 'Demo Mahallesi, Demo Caddesi', 39.90185, 32.86022),
  ],
  details: [detail('Hizmet', 'Çadır, su ve ilk yardım')],
};

export const demoStories = [outage, powerCut, roadwork, emergency];

// Örnekler, halkalar geliştirme boyunca görünsün diye 1 gün yerine 30 gün
// yayında kalır.
export const demoStoryDocuments = ({ now, geoPoint }) => demoStories.map(({ hoursAgo, places, ...story }) => ({
  ...story,
  ...(places && {
    places: places.map(({ latitude, longitude, ...item }) => ({ ...item, location: geoPoint(latitude, longitude) })),
  }),
  publishedAt: new Date(now.getTime() - hoursAgo * 3600_000),
  expiresAt: new Date(now.getTime() + 30 * 24 * 3600_000),
  sample: true,
}));
