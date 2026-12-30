# 02 – Fonksiyonel Gereksinimler

Bu belge ŞehirCep'in yaptığı işleri ve bu işlerin kurallarını tanımlar.

- **FR-x.y:** Fonksiyonel gereksinim. İlk sayı modülü gösterir.
- **BR-x:** İş kuralı. Birden çok ekranı ya da sunucu denetimini ilgilendirir.

## 1. Kimlik Doğrulama

| Kod | Gereksinim |
|---|---|
| FR-1.1 | Vatandaş ad soyad, e-posta, telefon ve şifreyle kayıt olur; hesap Vatandaş rolüyle açılır. |
| FR-1.2 | Kullanıcı e-posta ve şifreyle giriş yapar, rolüne özel ekrana yönlendirilir. |
| FR-1.3 | Uygulama açılırken önceki oturum geri yüklenir; yeniden giriş istenmez. |
| FR-1.4 | "Şifremi unuttum" ile e-postaya şifre sıfırlama bağlantısı gönderilir. |
| FR-1.5 | Misafir, giriş yapmadan herkese açık bilgileri görür. |
| FR-1.6 | Misafir kişisel bir işleme dokununca nedenini açıklayan giriş penceresi açılır. |
| FR-1.7 | Pasif yapılan ya da kullanıcı kaydı bulunmayan hesap içeri alınmaz. |

## 2. Arıza Bildirimi

| Kod | Gereksinim |
|---|---|
| FR-2.1 | Bildirim üç adımda oluşturulur: Fotoğraf ve Konum, Kategori, Onay. |
| FR-2.2 | Fotoğraf kamerayla çekilir ya da galeriden seçilir. |
| FR-2.3 | Konum telefondan alınır ya da haritadan seçilir. |
| FR-2.4 | Kategori seçilir: Yol & Kaldırım, Aydınlatma, Çöp & Temizlik, Su & Kanal, Park & Bahçe, Sokak Hayvanı. |
| FR-2.5 | Yakında aynı kategoride açık bildirim varsa gösterilir ve onu destekleme önerilir (BR-1). |
| FR-2.6 | Çözülen bir sorun sürüyorsa bildirimin detayından "Sorun devam ediyorsa bildir" ile yeni kayıt açılır; yeni kayıt önceki bildirimin adını taşır. |
| FR-2.7 | Vatandaş, ekip atanana kadar kendi bildirimini detayından iptal eder (BR-12). |

## 3. Harita ve Talep Takibi

| Kod | Gereksinim |
|---|---|
| FR-3.1 | Bildirimler haritada duruma göre renkli iğnelerle gösterilir. |
| FR-3.2 | Harita duruma göre süzülür; mahalle, sokak ya da sorun adıyla aranır. |
| FR-3.3 | Açık bildirim desteklenir, çözülen bildirim beğenilir (BR-2). |
| FR-3.4 | İşlemlerim ekranı vatandaşın arıza ve vefat bildirimlerini listeler. |
| FR-3.5 | Bildirim detayı fotoğrafı, konumu, açıklamayı ve süreç adımlarını gösterir. |
| FR-3.6 | Çözülen bildirimde ekibin çözüm notu ve varsa çalışma sonrası fotoğraf görünür. |

## 4. Talep Yönetimi

| Kod | Gereksinim |
|---|---|
| FR-4.1 | Birim Yöneticisi kendi biriminin, Sistem Yöneticisi bütün birimlerin taleplerini görür. |
| FR-4.2 | Talep, kategorisinin bağlı olduğu birim önerilerek ekibe atanır; yönetici başka birim seçebilir. |
| FR-4.3 | Yönetici biten işi onaylar ya da düzeltme notuyla ekibe geri gönderir. |
| FR-4.4 | Ana sayfa atama ve onay bekleyen işleri ve son işlemleri gösterir. |
| FR-4.5 | Her işlem kimin, ne zaman, ne yaptığı bilgisiyle geçmişe yazılır; son işlemler panellerde listelenir. |

## 5. Saha Görevleri

| Kod | Gereksinim |
|---|---|
| FR-5.1 | Saha Ekibi yalnızca kendi ekibine atanan görevleri görür. |
| FR-5.2 | Ekip görevi başlatır, yol tarifi alır, işi bitince onaya gönderir. |
| FR-5.3 | Onaya gönderirken çalışma notu zorunlu, çalışma sonrası fotoğraf isteğe bağlıdır. |
| FR-5.4 | Geri gönderilen görevde yöneticinin düzeltme notu gösterilir. |

## 6. Cenaze Hizmetleri

| Kod | Gereksinim |
|---|---|
| FR-6.1 | Vatandaş yakınının vefatını bildirir; bildirim onay beklemeden duyuru olarak yayımlanır. |
| FR-6.2 | Cenaze programı (gün, saat, vakit, cami, mezarlık) bildirimde girilir ya da "henüz belli değil" denip sonradan eklenir. |
| FR-6.3 | Cenaze Duyuruları yaklaşan törenleri, programı beklenenleri ve son bir haftayı listeler. |
| FR-6.4 | Cenaze gününden itibaren bildiren kişi mezar yerini haritada işaretler (BR-6). |
| FR-6.5 | Mezar yeri adla aranır, haritada gösterilir ve yol tarifi alınır. |
| FR-6.6 | Nakil aracı, taziye çadırı, masa ve sandalye için Cenaze Hizmetleri Hattı aranır. |
| FR-6.7 | Duyuru telefondaki uygulamalarla paylaşılır; bildiren kişi ya da Sistem Yöneticisi tarafından kaldırılır. Başkası duyuruyu yalnızca okur. |

## 7. Ulaşım

| Kod | Gereksinim |
|---|---|
| FR-7.1 | Hatlar numara, ad ya da durakla aranır; güzergâh, duraklar ve sefer saatleri gösterilir. |
| FR-7.2 | Yoldaki bütün otobüsler hattın haritasında ve durak listesinde görünür (BR-7). |
| FR-7.3 | Biniş durağı listeden, haritadan ya da en yakın durak olarak seçilir; gelen hatlar varış süresiyle listelenir. |
| FR-7.4 | İniş durağı da seçilirse yalnızca oraya giden hatlar gösterilir. |
| FR-7.5 | Vatandaş ulaşım kartını ekler, bakiyesini ve hareketlerini görür, deneme amaçlı yükleme yapar, kartı kaldırır (BR-8). |

## 8. Eczaneler ve Şehir Bilgileri

| Kod | Gereksinim |
|---|---|
| FR-8.1 | Gündüz açık eczaneler, mesai bitince nöbetçiler listelenir. |
| FR-8.2 | Konum izni varsa eczaneler yakından uzağa, uzaklıklarıyla sıralanır; ad ve adresle aranır. |
| FR-8.3 | Ana sayfadaki durum halkaları yalnızca yayında bir durum varken görünür (BR-9). |
| FR-8.4 | Şehirdeki Gelişmeler, şehir projelerini ve etkinlikleri konuya göre listeler. |
| FR-8.5 | Kent Rehberi, görülecek yerleri ve tesisleri tek haritada gösterir. |
| FR-8.6 | Şehrimizi Keşfet ve Tesisler, yerleri türe göre listeler. |
| FR-8.7 | Acil Toplanma Alanları, yayımlanan alanları uzaklığa göre sıralar ve her birine yol tarifi verir. Ana sayfadaki Toplanma durumundan da açılır. |
| FR-8.8 | Ana sayfa hava durumunu, dolar, euro, gram altın ve gram gümüş fiyatlarını gösterir. |

## 9. Bildirimler ve Profil

| Kod | Gereksinim |
|---|---|
| FR-9.1 | Talebi ekibe atanınca, çalışma başlayınca ve sorun çözülünce vatandaşa uygulama içi bildirim gelir. |
| FR-9.2 | Bildirime dokununca okundu sayılır ve ilgili kayıt açılır. |
| FR-9.3 | Vatandaş adını, telefonunu, mahallesini ve bildirim tercihlerini günceller. |
| FR-9.4 | Bütün roller profil fotoğrafı ekler, yerleştirir ve kaldırır; fotoğrafı yalnızca sahibi görür. |
| FR-9.5 | Şifre, mevcut şifre doğrulandıktan sonra değiştirilir. |
| FR-9.6 | Yardım ekranında sık sorulan sorular aranır. |

## 10. Yönetim ve Raporlar

| Kod | Gereksinim |
|---|---|
| FR-10.1 | Sistem Yöneticisi personel hesabı oluşturur; kişi şifresini e-postasına gelen bağlantıyla belirler. |
| FR-10.2 | Kullanıcının adı, rolü, birimi ve hesap durumu değiştirilir. |
| FR-10.3 | Rollerin yetkileri tek ekrandan açılıp kapatılır. |
| FR-10.4 | Birim eklenir ve silinir (BR-10). |
| FR-10.5 | Gözlemci, talepleri süreç durumuna, birime ve kategoriye göre dağılımlarıyla inceler. |

## 11. Talep Yaşam Döngüsü

```mermaid
stateDiagram-v2
  direction TB
  state "Atama Bekliyor" as received
  state "Ekibe Atandı" as assigned
  state "İşlemde" as inProgress
  state "Onay Bekliyor" as awaitingApproval
  state "Tamamlandı" as completed
  state "İptal Edildi" as cancelled
  [*] --> received: Vatandaş bildirir
  received --> assigned: Yönetici atar
  received --> cancelled: Vatandaş iptal eder
  assigned --> inProgress: Ekip başlatır
  inProgress --> awaitingApproval: Ekip onaya gönderir
  awaitingApproval --> completed: Yönetici onaylar
  awaitingApproval --> assigned: Yönetici geri gönderir
  completed --> [*]
  cancelled --> [*]
```

| Durum | Personelde görünen | Vatandaşta görünen |
|---|---|---|
| `received` | Atama Bekliyor | Açık (İşlemlerim'de "Alındı") |
| `assigned` | Ekibe Atandı | İnceleniyor |
| `inProgress` | İşlemde | İnceleniyor |
| `awaitingApproval` | Onay Bekliyor | İnceleniyor |
| `completed` | Tamamlandı | Çözüldü |
| `cancelled` | Listelenmez | İptal Edildi (yalnızca İşlemlerim'de) |

Tamamlanmamış ve iptal edilmemiş bir talep başka birime aktarılabilir; bu durumda yeniden "Ekibe Atandı" olur.

## 12. İş Kuralları

| Kod | Kural |
|---|---|
| BR-1 | Benzer bildirim uyarısı, aynı kategoride ve 150 metre içindeki açık kayıtlar için çıkar. |
| BR-2 | Herkes bir bildirimi bir kez destekler; kendi açık bildirimini destekleyemez. |
| BR-3 | Bildirim, kategorisinin bağlı olduğu birime düşer. |
| BR-4 | Her durum değişikliği aynı işlemde bir geçmiş kaydıyla yazılır; geçmiş değiştirilemez ve silinemez. |
| BR-5 | Haritada ve cenaze duyurusunda bildirenin adı ve telefonu yer almaz. |
| BR-6 | Mezar yeri, cenaze gününden itibaren ve seçilen mezarlığın 3 km çevresinde işaretlenir; kaydedilince cenaze programı değiştirilemez. |
| BR-7 | Otobüslerin yeri ve varış süreleri sefer saatlerinden hesaplanır. |
| BR-8 | Kart numarası 10 hanelidir. Bir seferde 10–1.000 ₺ yüklenir, bakiye 5.000 ₺'yi geçemez. Kaldırılan kartın bakiyesi saklanır. |
| BR-9 | Kesinti, yol çalışması ve toplanma durumları, bitişi ayrıca belirtilmedikçe 1 gün yayında kalır. |
| BR-10 | Bağlı kullanıcısı, talebi ya da kategorisi olan birim silinemez. |
| BR-11 | Sistemde her zaman en az bir aktif Sistem Yöneticisi bulunur; kimse kendi rolünü ya da hesap durumunu değiştiremez. |
| BR-12 | Bildirimi yalnızca yapan kişi ve yalnızca ekip atanmadan önce iptal eder. İptal edilen bildirim silinmez; haritadan ve personel listelerinden kalkar, yeniden açılamaz. |

## 13. Doğrulamalar

| Alan | Kural |
|---|---|
| Ad soyad | Kayıtta ad ve soyad birlikte girilir |
| E-posta | Geçerli biçimde ve daha önce kullanılmamış olmalıdır |
| Şifre | Kayıtta ve şifre değişikliğinde en az 8 karakter |
| Arıza bildirimi | Fotoğraf, konum ve kategori zorunlu; açıklama isteğe bağlı, en çok 250 karakter |
| Onaya gönderme | Çalışma notu zorunlu |
| Geri gönderme | Düzeltme notu zorunlu |
| Vefat bildirimi | Ad soyad zorunlu; program girilecekse gün, saat, vakit, cami ve mezarlık birlikte |
| Fotoğraf | JPEG olarak küçültülür; bildirimde en çok 700 KB, profilde en çok 200 KB |

Bu kuralların veri bütünlüğünü ve yetkiyi ilgilendirenleri Firestore Security Rules ile sunucuda da denetlenir.
