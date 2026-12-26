// Ana sayfadaki halkaların örnek durumları. Yer ve kurumlar kurgudur; kimlikleri
// `ornek-durum-` ile başlar ve örnek bildirimlerle birlikte tek komutla silinir
// (seed_demo_reports.mjs --sil).
//
// Gerçek kurulumda kesintiler (`outage` su, `power` elektrik), yol çalışması
// (`roadwork`) ve acil toplanma yeri (`assembly`) `city_stories` koleksiyonuna aynı alanlarla eklenir. Durum paylaşıldıktan 1 gün sonra
// kendiliğinden kalkar; daha kısa ya da uzun sürecekse `expiresAt` yazılır.
const detail = (label, value) => ({ label, value });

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
  headline: 'Deneme: Örnek Park toplanma yeri açıldı',
  description: 'Bu bir denemedir. Acil durumda gidilecek yerler burada bildirilir.',
  details: [detail('Alan', 'Örnek Park'), detail('Adres', 'Örnek Mahalle, Örnek Sokak'), detail('Hizmet', 'Çadır, su ve ilk yardım')],
};

export const demoStories = [outage, powerCut, roadwork, emergency];

// Örnekler, halkalar geliştirme boyunca görünsün diye 1 gün yerine 30 gün
// yayında kalır.
export const demoStoryDocuments = ({ now }) => demoStories.map(({ hoursAgo, ...story }) => ({
  ...story,
  publishedAt: new Date(now.getTime() - hoursAgo * 3600_000),
  expiresAt: new Date(now.getTime() + 30 * 24 * 3600_000),
  sample: true,
}));
