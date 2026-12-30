// P-5.5 – Görülecek yerler ve tesisler

// Şehirdeki yerler (`city_places`): Kent Rehberi haritası, Şehrimizi Keşfet ve
// Tesisler bölümleri bu kayıtları gösterir. Yerlerin adı ile konumu
// OpenStreetMap'tendir. Tesislerin çalışma saatleri örnektir (`sample: true`);
// uygulama bunu ekranda belirtir. Uygulamayı kullanan ilin yerleri Firebase
// konsolundan ya da belediyenin yönetim panelinden girilir.
//
// `type` yerin bölümünü de belirler (lib/models/city_place.dart):
//   görülecek yer: historic, museum, park
//   tesis: library, sports, culture, youth
// `image` uygulamadaki hazır görselin adıdır
// (lib/screens/citizen/content_widgets.dart); yoksa türün simgesi gösterilir.
const detail = (label, value) => ({ label, value });
const paragraphs = (...texts) => texts.join('\n\n');

const sights = [
  {
    id: 'anitkabir',
    name: 'Anıtkabir',
    type: 'historic',
    district: 'Mebusevleri Mahallesi, Çankaya',
    summary: 'Mustafa Kemal Atatürk’ün anıt mezarı; Aslanlı Yol, Tören Meydanı ve müzesiyle şehrin en çok ziyaret edilen yerlerinden biri.',
    body: paragraphs(
      'Anıtkabir’in yapımı 1944’te başladı ve 1953’te tamamlandı. Mimarları Emin Onat ile Orhan Arda’dır.',
      'Ziyaret Aslanlı Yol’dan başlar ve Tören Meydanı’na ulaşır. Alandaki Atatürk ve Kurtuluş Savaşı Müzesi’nde Atatürk’ün kişisel eşyaları sergilenir.',
    ),
    image: 'monument',
    details: [detail('Öne Çıkanlar', 'Aslanlı Yol, Mozole, müze'), detail('Ücret', 'Ücretsiz')],
    latitude: 39.92501, longitude: 32.8369,
  },
  {
    id: 'ankara-kalesi',
    name: 'Ankara Kalesi',
    type: 'historic',
    district: 'Kale Mahallesi, Altındağ',
    summary: 'Şehre tepeden bakan surlar, dar sokaklar ve eski Ankara evleri.',
    body: paragraphs(
      'İlk yapım tarihi kesin bilinmeyen kale Roma, Bizans, Selçuklu ve Osmanlı dönemlerinde onarılarak kullanıldı.',
      'İç kalenin sokaklarında eski evler, el sanatları dükkânları ve küçük lokantalar bulunur. Surlardan şehrin manzarası, en güzel gün batımında izlenir.',
    ),
    image: 'castle',
    details: [detail('Öne Çıkanlar', 'Şehir manzarası, eski evler'), detail('Ücret', 'Ücretsiz')],
    latitude: 39.94149, longitude: 32.86543,
  },
  {
    id: 'anadolu-medeniyetleri-muzesi',
    name: 'Anadolu Medeniyetleri Müzesi',
    type: 'museum',
    district: 'Kale Mahallesi, Altındağ',
    summary: 'Anadolu’nun binlerce yıllık geçmişini anlatan eserler, iki Osmanlı yapısında sergileniyor.',
    body: paragraphs(
      'Müze, Mahmut Paşa Bedesteni ile Kurşunlu Han’da yer alır. Paleolitik Çağ’dan başlayan eserler dönem dönem sergilenir.',
      'Müze 1997’de Avrupa’da Yılın Müzesi seçildi. Ankara Kalesi’ne yürüyüş uzaklığındadır; ikisi aynı gün gezilebilir.',
    ),
    image: 'museum',
    details: [detail('Öne Çıkanlar', 'Hitit eserleri, Çatalhöyük buluntuları')],
    latitude: 39.93795, longitude: 32.86176,
  },
  {
    id: 'hamamonu',
    name: 'Hamamönü',
    type: 'historic',
    district: 'Hacettepe Mahallesi, Altındağ',
    summary: 'Restore edilmiş Ankara evleri arasında el sanatları, kahve ve yöresel lezzetler.',
    body: 'Cumbalı evlerin sıralandığı sokaklar yürüyerek gezilir. Evlerin bir bölümü bugün kafe, el sanatları dükkânı ve kültür evi olarak kullanılıyor.',
    image: 'streets',
    details: [detail('Öne Çıkanlar', 'Tarihi evler, el sanatları'), detail('Ücret', 'Ücretsiz')],
    latitude: 39.93347, longitude: 32.86608,
  },
  {
    id: 'haci-bayram-veli-camii',
    name: 'Hacı Bayram Veli Camii',
    type: 'historic',
    district: 'Hacı Bayram Mahallesi, Altındağ',
    summary: '15. yüzyıldan kalan cami, Roma döneminin Augustus Tapınağı ile yan yana.',
    body: 'Cami, Hacı Bayram Veli’nin türbesiyle birlikte şehrin en eski meydanlarından birindedir. Hemen yanındaki Augustus Tapınağı’nın duvarlarında İmparator Augustus’un yaptıklarını anlatan yazıt bulunur.',
    image: 'mosque',
    details: [detail('Öne Çıkanlar', 'Türbe, Augustus Tapınağı'), detail('Ücret', 'Ücretsiz')],
    latitude: 39.94435, longitude: 32.85791,
  },
  {
    id: 'kugulu-park',
    name: 'Kuğulu Park',
    type: 'park',
    district: 'Çankaya Mahallesi, Çankaya',
    summary: 'Adını göletindeki kuğulardan alan, şehrin ortasında küçük bir mola yeri.',
    body: 'Park, Tunalı Hilmi Caddesi’nin başındadır. Göletteki kuğular ve ördekler çocukların gözdesidir; çevresinde kafeler ve mağazalar bulunur.',
    image: 'swans',
    details: [detail('Öne Çıkanlar', 'Kuğular, gölet'), detail('Ücret', 'Ücretsiz')],
    latitude: 39.90185, longitude: 32.86022,
  },
  {
    id: 'genclik-parki',
    name: 'Gençlik Parkı',
    type: 'park',
    district: 'Hacı Bayram Mahallesi, Altındağ',
    summary: 'Büyük havuzu ve yürüyüş yollarıyla 1943’ten beri şehrin buluşma yeri.',
    body: 'Ulus ile gar arasındaki park, geniş havuzu ve ağaçlı yollarıyla bilinir. Akşamları ışıklandırılan havuzun çevresi yürüyüş için uygundur.',
    image: 'park',
    details: [detail('Öne Çıkanlar', 'Büyük havuz, yürüyüş yolları'), detail('Ücret', 'Ücretsiz')],
    latitude: 39.93725, longitude: 32.84961,
  },
];

const facilities = [
  {
    id: 'adnan-otuken-kutuphanesi',
    name: 'Adnan Ötüken İl Halk Kütüphanesi',
    type: 'library',
    district: 'Namık Kemal Mahallesi, Çankaya',
    summary: 'Ödünç kitap ve çalışma salonları.',
    details: [detail('Saat', 'Her gün 09.00 – 23.00'), detail('Hizmetler', 'Ödünç kitap, çalışma salonu'), detail('Ücret', 'Ücretsiz')],
    latitude: 39.91962, longitude: 32.85079,
  },
  {
    id: 'milli-kutuphane',
    name: 'Millî Kütüphane',
    type: 'library',
    district: 'Yukarı Bahçelievler Mahallesi, Çankaya',
    summary: 'Araştırma ve ders çalışma salonları.',
    details: [detail('Saat', 'Her gün 09.00 – 23.00'), detail('Hizmetler', 'Okuma ve araştırma salonları')],
    latitude: 39.9162, longitude: 32.82664,
  },
  {
    id: 'selim-sirri-tarcan-spor-salonu',
    name: 'Selim Sırrı Tarcan Spor Salonu',
    type: 'sports',
    district: 'Hacı Bayram Mahallesi, Altındağ',
    summary: 'Voleybol ve salon sporları karşılaşmaları.',
    details: [detail('Saat', 'Her gün 08.00 – 22.00'), detail('Hizmetler', 'Salon sporları, tribün')],
    latitude: 39.93467, longitude: 32.84893,
  },
  {
    id: 'ankara-spor-salonu',
    name: 'Ankara Spor Salonu',
    type: 'sports',
    district: 'Hacı Bayram Mahallesi, Altındağ',
    summary: 'Basketbol karşılaşmaları ve büyük salon etkinlikleri.',
    details: [detail('Saat', 'Etkinlik günlerinde açık'), detail('Hizmetler', 'Basketbol, salon etkinlikleri')],
    latitude: 39.93792, longitude: 32.84391,
  },
  {
    id: 'dogan-tasdelen-csm',
    name: 'Doğan Taşdelen Çağdaş Sanatlar Merkezi',
    type: 'culture',
    district: 'Kavaklıdere Mahallesi, Çankaya',
    summary: 'Sergiler, söyleşiler ve gösteriler.',
    details: [detail('Saat', 'Pazartesi dışında 10.00 – 19.00'), detail('Hizmetler', 'Sergi salonları, etkinlikler')],
    latitude: 39.90863, longitude: 32.85755,
  },
  {
    id: 'zubeyde-hanim-genclik-merkezi',
    name: 'Zübeyde Hanım Gençlik Merkezi',
    type: 'youth',
    district: 'Zübeyde Hanım Mahallesi, Altındağ',
    summary: 'Gençler için kurslar, atölyeler ve çalışma alanı.',
    details: [detail('Saat', 'Hafta içi 09.00 – 18.00'), detail('Hizmetler', 'Kurslar, atölyeler')],
    latitude: 39.95034, longitude: 32.84544,
  },
].map((place) => ({ ...place, body: '', image: null, sample: true }));

export const cityPlaces = [...sights.map((place) => ({ ...place, sample: false })), ...facilities]
  .map((place, index) => ({ ...place, order: index + 1 }));
