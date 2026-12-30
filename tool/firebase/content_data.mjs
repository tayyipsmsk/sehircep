// P-5.4 – Haberler, eczaneler, yardım soruları

// Belediyenin yayımladığı içerik: haberler, eczane nöbet çizelgesi ve yardım
// soruları. Haberlerdeki yer ve tarihler ile eczaneler kurgudur
// (`sample: true`); uygulama bunu ekranda belirtir. Gerçek kurulumda içerik
// Firebase konsolundan ya da belediyenin yönetim panelinden girilir.
//
// Haberler şehrin olumlu gelişmelerini ve etkinliklerini anlatır; kesinti ve yol
// çalışması gibi aksaklıklar burada yer almaz, görülecek yerler ise
// place_data.mjs içindedir. Konular: project, event, transport, environment.
//
// `image` uygulamadaki hazır görselin adıdır
// (lib/screens/citizen/content_widgets.dart); yoksa konunun çizimi gösterilir.
const at = (time) => new Date(`${time}:00+03:00`);
const detail = (label, value) => ({ label, value });
const paragraphs = (...texts) => texts.join('\n\n');

export const news = [
  {
    id: 'yeni-kopru',
    title: 'Yeni köprü ulaşıma açılıyor',
    category: 'project',
    summary: 'Şehrin iki yakasını bağlayan köprüde çalışmalar tamamlandı; açılış cumartesi günü yapılacak.',
    body: paragraphs(
      'Köprü, iki yaka arasındaki yolculuğu kısaltacak ve şehir merkezindeki trafiği azaltacak. Köprüde iki yönlü araç yolu, bisiklet yolu ve engelsiz yaya yolu bulunuyor.',
      'Açılıştan sonra bazı otobüs hatları köprüden geçecek. Güncel güzergâhları menüdeki Ulaşım & Akıllı Durak bölümünden izleyebilirsiniz.',
    ),
    image: 'bridge',
    details: [detail('Yer', 'Örnek Köprü'), detail('Açılış', 'Cumartesi 14.00'), detail('Uzunluk', '420 metre')],
    publishedAt: at('2026-12-24T10:00'),
  },
  {
    id: 'yeni-hastane',
    title: 'Yeni şehir hastanesi hasta kabulüne başladı',
    category: 'project',
    summary: 'Acil servis ve poliklinikler hizmette; diğer bölümler sırayla açılacak.',
    body: paragraphs(
      'Yeni hastanede acil servis 24 saat, poliklinikler hafta içi hizmet veriyor. Yataklı bölümler önümüzdeki haftalarda sırayla açılacak.',
      'Hastaneye ulaşım için otobüs seferleri artırıldı ve girişe engelsiz bir durak yapıldı.',
    ),
    image: 'hospital',
    details: [detail('Yer', 'Örnek Şehir Hastanesi'), detail('Saat', 'Acil servis 24 saat açık')],
    publishedAt: at('2026-12-24T09:30'),
  },
  {
    id: 'acik-hava-konseri',
    title: 'Kent Meydanı’nda açık hava konseri',
    category: 'event',
    summary: 'Sevilen halk ezgileri cumartesi akşamı meydanda; konser herkese açık ve ücretsiz.',
    body: paragraphs(
      'Şehrin müzisyenleri cumartesi akşamı Kent Meydanı’nda buluşuyor. Konserde sevilen halk ezgileri ve yöre türküleri seslendirilecek.',
      'Alana toplu taşımayla gelmenizi öneririz. Yağış olursa konser Kültür Merkezi salonunda yapılacak.',
    ),
    image: 'concert',
    details: [detail('Yer', 'Kent Meydanı'), detail('Saat', 'Cumartesi 20.00'), detail('Ücret', 'Ücretsiz')],
    publishedAt: at('2026-12-24T09:00'),
  },
  {
    id: 'yenilenen-parklar',
    title: 'Göl kenarındaki yürüyüş yolu yenilendi',
    category: 'environment',
    summary: 'Yeni ağaçlar, oturma alanları ve aydınlatmayla park günün her saati gezilebiliyor.',
    body: paragraphs(
      'Göl çevresindeki yürüyüş yolu baştan sona yenilendi. Yol boyunca yeni fidanlar dikildi, oturma alanları ve aydınlatma eklendi.',
      'Parkta çocuk oyun alanı, bisiklet yolu ve engelsiz girişler de bulunuyor.',
    ),
    image: 'park',
    details: [detail('Yer', 'Örnek Göl Parkı'), detail('Saat', 'Her gün açık')],
    publishedAt: at('2026-12-23T16:30'),
  },
  {
    id: 'yeni-otobus-terminali',
    title: 'Yeni otobüs terminali hizmete açıldı',
    category: 'transport',
    summary: 'Kapalı bekleme salonu ve engelsiz peronlarıyla yeni terminal yolcularını ağırlamaya başladı.',
    body: paragraphs(
      'Yeni terminalde kapalı bekleme salonu, engelsiz peronlar ve yön bulmayı kolaylaştıran bilgi ekranları bulunuyor.',
      'Hatların güzergâhlarını, sefer saatlerini ve yoldaki otobüsleri menüdeki Ulaşım & Akıllı Durak bölümünden izleyebilirsiniz.',
    ),
    image: 'transport',
    details: [detail('Yer', 'Örnek Terminal'), detail('Saat', '06.00 – 24.00')],
    publishedAt: at('2026-12-22T10:00'),
  },
].map((item) => ({ ...item, image: item.image ?? null, sample: true }));

// Haftalık eczane nöbet çizelgesi. Nöbet, eczanelerin kapandığı saatte başlar ve
// ertesi sabah biter; saatler günün dakikasıdır (19.00 = 1140, 09.00 = 540).
// Uygulama her akşam o günün eczanelerini kendiliğinden gösterir ve kullanıcıya
// uzaklığına göre sıralar. Eczaneler gibi yerleri de kurgudur.
// Eczaneler (`pharmacies`) ve nöbet çizelgesi (`duty_pharmacies`). Yerler ve
// telefonlar kurgudur; 000 ile başlayan numara hiçbir aboneye ait olamaz.
// Pazar günü yalnızca o günün nöbetçileri açıktır.
const samplePharmacies = [
  { id: 'ornek', name: 'Örnek Eczanesi', address: 'Örnek Mahalle · Örnek Sokak No: 1', latitude: 39.9203, longitude: 32.8546 },
  { id: 'demo', name: 'Demo Eczanesi', address: 'Demo Mahallesi · Demo Caddesi No: 2', latitude: 39.9216, longitude: 32.8262 },
  { id: 'sehir', name: 'Şehir Örnek Eczanesi', address: 'Merkez Örnek · Örnek Cadde No: 3', latitude: 39.9417, longitude: 32.8553 },
  { id: 'meydan', name: 'Meydan Örnek Eczanesi', address: 'Merkez Örnek · Kent Meydanı No: 4', latitude: 39.9075, longitude: 32.8603 },
  { id: 'cinar', name: 'Çınar Örnek Eczanesi', address: 'Çınar Örnek Mahallesi · Çınar Sokak No: 5', latitude: 39.933, longitude: 32.877 },
  { id: 'gol', name: 'Göl Örnek Eczanesi', address: 'Göl Mahallesi · Göl Sokak No: 6', latitude: 39.9028, longitude: 32.8412 },
  { id: 'okul', name: 'Okul Örnek Eczanesi', address: 'Okul Mahallesi · Okul Caddesi No: 7', latitude: 39.9282, longitude: 32.8437 },
  { id: 'istasyon', name: 'İstasyon Örnek Eczanesi', address: 'İstasyon Mahallesi · Gar Caddesi No: 8', latitude: 39.9361, longitude: 32.8389 },
].map((pharmacy, index) => ({ ...pharmacy, phone: `0312 000 00 0${index + 1}` }));

const weekdayNames = ['pazartesi', 'sali', 'carsamba', 'persembe', 'cuma', 'cumartesi', 'pazar'];
const onDuty = (day) => [0, 1, 2].map((offset) => samplePharmacies[(day + offset) % 5]);

export const pharmacies = samplePharmacies.map((pharmacy, index) => ({
  ...pharmacy,
  opensAt: 9 * 60,
  closesAt: 19 * 60,
  weekdays: onDuty(6).includes(pharmacy) ? [1, 2, 3, 4, 5, 6, 7] : [1, 2, 3, 4, 5, 6],
  order: index + 1,
  sample: true,
}));

export const dutyRosters = weekdayNames.map((id, day) => ({
  id,
  weekday: day + 1,
  startsAt: 19 * 60,
  endsAt: 9 * 60,
  pharmacies: onDuty(day).map(({ id: _, ...pharmacy }) => pharmacy),
  sample: true,
}));

export const helpArticles = [
  {
    id: 'ariza-bildirimi',
    question: 'Nasıl arıza bildirimi oluştururum?',
    answer: 'Alt menüdeki Arıza Bildir düğmesine dokunun. Fotoğraf ve konum ekleyip kategoriyi seçin, ardından bildiriminizi gözden geçirip gönderin.',
  },
  {
    id: 'talep-takibi',
    question: 'Talebimin durumunu nasıl takip ederim?',
    answer: 'Alt menüden İşlemlerim ekranını açın. Arıza ve vefat bildirimleriniz ayrı sekmelerde, güncel durumlarıyla listelenir. Ekip görevlendirilene kadar arıza bildiriminizi ayrıntısından iptal edebilirsiniz.',
  },
  {
    id: 'girissiz-kullanim',
    question: 'Giriş yapmadan neleri kullanabilirim?',
    answer: 'Haberler, su kesintileri, nöbetçi eczaneler, kent rehberi, tesisler, harita, hatlar ve duraklar, cenaze duyuruları ve mezar yeri arama giriş yapmadan kullanılabilir. Arıza ve vefat bildirimi, talep takibi ve ulaşım kartı için giriş yapmanız gerekir.',
  },
  {
    id: 'vefat-bildirimi',
    question: 'Bir vefatı nasıl bildiririm?',
    answer: 'Menüden Cenaze Hizmetleri bölümünü açıp Vefat Bildir adımlarını izleyin; duyuru hemen yayımlanır. Nakil aracı, taziye çadırı, masa ve sandalye için Cenaze Hizmetleri Hattı’nı arayın.',
  },
  {
    id: 'program-ve-mezar-yeri',
    question: 'Cenaze programını ve mezar yerini nasıl eklerim?',
    answer: 'Cenaze Hizmetleri ekranının sonundaki Bildirdiğim Vefatlar bölümünden duyurunuzu açın; İşlemlerim ekranında da bulunur. Program belli olunca Programı Ekle düğmesiyle ekleyin; cenaze gününden itibaren Mezar Yerini Kaydet düğmesiyle mezarı haritada işaretleyin.',
  },
  {
    id: 'ulasim-karti',
    question: 'Ulaşım kartımı nasıl eklerim?',
    answer: 'Menüden Ulaşım & Akıllı Durak bölümünü açıp Ulaşım Kartım’a dokunun. Kart Ekle düğmesine basıp kartın üzerindeki 10 haneli numarayı yazın. Ardından bakiyenizi ve son işlemlerinizi görür, Bakiye Yükle ile yükleme yaparsınız. Kart sistemi deneme amaçlıdır; gerçek ödeme alınmaz.',
  },
  {
    id: 'bildirim-tercihleri',
    question: 'Bildirim tercihlerimi nasıl değiştiririm?',
    answer: 'Profil ve Ayarlar ekranındaki Bildirim Tercihleri bölümünden hangi konularda bildirim almak istediğinizi seçebilirsiniz.',
  },
].map((article, index) => ({ ...article, order: index + 1 }));
