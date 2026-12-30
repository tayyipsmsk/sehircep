# 05 – Arayüz ve Deneyim

## 1. Tasarım İlkeleri

1. **Tek uygulama:** Vatandaş ekranları ve personel panelleri aynı renkleri, kartları ve gezinme düzenini kullanır.
2. **Role uygun ekran:** Herkes yalnızca kendi işiyle ilgili menüleri görür.
3. **Önce yapılacak iş:** Personel ana sayfasında bekleyen iş en üsttedir.
4. **Sade ana sayfa:** Vatandaş ana sayfası telefon ekranına kaydırmadan sığar.
5. **Açık dil:** Metinler Türkçedir; hata mesajı sorunu ve çözümü söyler.
6. **Boş gösterge yok:** Yayında durum yoksa halkası da görünmez.

## 2. Gezinme

```mermaid
flowchart TD
  A["Açılış"] --> B{"Oturum var mı?"}
  B -->|Hayır| C["Giriş"]
  C --> D["Kayıt"]
  C -->|Misafir| E["Vatandaş ana sayfası"]
  B -->|Evet| F{"Rol"}
  C -->|Giriş yapıldı| F
  F -->|Vatandaş| E
  F -->|Birim Yöneticisi| G["Birim paneli"]
  F -->|Saha Ekibi| H["Saha paneli"]
  F -->|Sistem Yöneticisi| I["Yönetim paneli"]
  F -->|Gözlemci| J["Gözlemci paneli"]
```

**Alt menü**

| Rol | Sekmeler |
|---|---|
| Vatandaş | Ana sayfa, Harita, Arıza Bildir, İşlemlerim, Profil |
| Birim Yöneticisi | Ana sayfa, Talepler, Hesabım |
| Saha Ekibi | Ana sayfa, Görevlerim, Hesabım |
| Sistem Yöneticisi | Ana sayfa, Talepler, Yönetim, Hesabım |
| Gözlemci | Ana sayfa, Raporlar, Talepler, Hesabım |

**Vatandaşın sol paneli**

| Grup | Bölümler |
|---|---|
| Hizmetler | Ulaşım & Akıllı Durak, Eczaneler, Acil Toplanma Alanları, Cenaze Hizmetleri |
| Şehir Yaşamı | Şehirdeki Gelişmeler, Kent Rehberi, Şehrimizi Keşfet, Tesisler |

## 3. Ekran Listesi

**Giriş** – `lib/screens/auth/`

| # | Ekran | İçerik |
|---|---|---|
| 1 | Açılış | Logo, önceki oturumun açılması |
| 2 | Giriş | E-posta ve şifre, şifre sıfırlama, misafir girişi |
| 3 | Kayıt | Vatandaş hesabı oluşturma |

**Vatandaş** – `lib/screens/citizen/`

| # | Ekran | İçerik |
|---|---|---|
| 4 | Ana sayfa | Selamlama, hava durumu, durumlar, haberler, kurlar |
| 5 | Durum görüntüleyici | Kesinti, yol çalışması, toplanma, nöbetçi eczane ve cenaze durumları |
| 6 | Harita | Bildirim iğneleri, arama, durum süzgeci |
| 7 | Arıza Bildir | Üç adımlı bildirim formu |
| 8 | Konum seçme | Haritadan yer işaretleme |
| 9 | Bildirim Detayı | Fotoğraf, konum, süreç, destekleme, kendi bildirimini iptal |
| 10 | İşlemlerim | Arıza ve vefat bildirimleri |
| 11 | Bildirimler | Taleplerdeki gelişmeler |
| 12 | Şehirdeki Gelişmeler | Konuya göre haberler |
| 13 | Haber detayı | Haberin tamamı |
| 14 | Eczaneler | Açık ve nöbetçi eczaneler, arama, uzaklık |
| 15 | Acil Toplanma Alanları | Yayımlanan alanlar, uzaklık ve yol tarifi |
| 16 | Kent Rehberi | Görülecek yerler ve tesisler haritası |
| 17 | Şehrimizi Keşfet | Görülecek yerler |
| 18 | Tesisler | Belediye tesisleri |
| 19 | Yer detayı | Tanıtım, bilgiler, yol tarifi |

**Cenaze hizmetleri** – `lib/screens/funeral/`

| # | Ekran | İçerik |
|---|---|---|
| 20 | Cenaze Hizmetleri | Hizmetler, hat, kendi duyuruları |
| 21 | Vefat Bildir | Duyuru bilgileri ve cenaze programı |
| 22 | Cenaze programı | Programı sonradan ekleme ya da değiştirme |
| 23 | Vefat Bildirimi | Duyuru detayı, mezar yeri, paylaşma, kaldırma; başkasına salt okunur |
| 24 | Cenaze Duyuruları | Yayındaki duyurular |
| 25 | Mezar Yeri Bul | Adla arama, harita, yol tarifi |

**Ulaşım** – `lib/screens/transport/`

| # | Ekran | İçerik |
|---|---|---|
| 26 | Ulaşım & Akıllı Durak | Hatlar, duraklar ve kart girişi |
| 27 | Hatlar | Hat arama ve liste |
| 28 | Hat Detayı | Güzergâh, yoldaki otobüsler, sefer saatleri |
| 29 | Duraklar | Biniş ve iniş durağı, gelen hatlar |
| 30 | Ulaşım Kartım | Bakiye, yükleme, hareketler |

**Profil** – `lib/screens/profile/`

| # | Ekran | İçerik |
|---|---|---|
| 31 | Profil | Kişisel bilgiler, bildirim tercihleri |
| 32 | Fotoğraf yerleştirme | Profil fotoğrafını kare içine alma |
| 33 | Şifre Değiştir | Mevcut ve yeni şifre |
| 34 | Gizlilik ve İzinler | Uygulama izinleri ve yasal metinler |
| 35 | Yardım | Sık sorulan sorular |

**Personel** – `lib/screens/manager/`, `field/`, `admin/`, `observer/`, `staff/`

| # | Ekran | Roller |
|---|---|---|
| 36 | Birim Yöneticisi ana sayfası | Birim Yöneticisi |
| 37 | Talepler | Birim Yöneticisi, Sistem Yöneticisi, Gözlemci |
| 38 | Talep detayı | Birim Yöneticisi, Sistem Yöneticisi, Gözlemci (yalnızca görüntüler) |
| 39 | Saha Ekibi ana sayfası | Saha Ekibi |
| 40 | Görevlerim | Saha Ekibi |
| 41 | Görev Detayı | Saha Ekibi |
| 42 | Sistem Yöneticisi ana sayfası | Sistem Yöneticisi |
| 43 | Yönetim | Sistem Yöneticisi |
| 44 | Kullanıcılar | Sistem Yöneticisi |
| 45 | Kullanıcı ekleme ve düzenleme | Sistem Yöneticisi |
| 46 | Roller ve Yetkiler | Sistem Yöneticisi |
| 47 | Rolün yetkileri | Sistem Yöneticisi |
| 48 | Birimler ve Ekipler | Sistem Yöneticisi |
| 49 | Gözlemci ana sayfası | Gözlemci |
| 50 | Raporlar | Gözlemci |
| 51 | Hesabım | Dört personel rolü |

## 4. Ekran Durumları

Sunucudan veri okuyan ekranlar aynı bileşenleri kullanır:

| Durum | Bileşen | Görünüm |
|---|---|---|
| Yükleniyor | `LoadingView` | Dönen gösterge ve açıklama |
| Hata | `ErrorRetryView` | Neden ve "Tekrar dene" düğmesi |
| Boş | `EmptyStateView` | Simge, açıklama ve varsa sonraki adım |
| Kısmi hata | `ErrorBanner` | İçeriğin üstünde dar uyarı; içerik görünmeye devam eder |

Kaydetme sırasında düğme kapanır; sonuç kısa bir mesajla bildirilir.

## 5. Renkler

| Kullanım | Renk |
|---|---|
| Ana renk: düğmeler, seçili alanlar | `#0C6E73` |
| Koyu ana renk: öne çıkan kartlar | `#07575E` |
| Metin / ikincil metin | `#14383B` / `#647779` |
| Zemin / kart | `#F1F7F6` / `#FFFFFF` |
| Kart kenarı | `#D8E6E4` |
| Yumuşak vurgu | `#E2F1EE` |

| Bildirim durumu | Renk |
|---|---|
| Açık | `#C44843` |
| İnceleniyor | `#B07A00` |
| Çözüldü | `#398B61` |
| İptal Edildi | `#647779` |

| Rol | Renk |
|---|---|
| Vatandaş | `#32698A` |
| Birim Yöneticisi | `#07575E` |
| Saha Ekibi | `#977006` |
| Sistem Yöneticisi | `#7A3E8E` |
| Gözlemci | `#5A6B6D` |

Rol rengi unvan etiketinde ve profil dairesinde aynıdır. Durum yalnızca renkle değil, yazıyla da belirtilir. Marka renkleri `lib/core/theme/app_brand.dart`, rol renkleri `role_style.dart` dosyasındadır; logo kendi renklerini taşır.

## 6. Bileşenler

- **Kart:** Beyaz zemin, ince kenar, yuvarlak köşe; içerik kartlarda gruplanır.
- **Birincil düğme:** Dolu ana renk; ekranda tek ana işlem öne çıkar.
- **Durum etiketi:** Renkli, kısa yazılı küçük etiket.
- **Süzgeç:** Yatay, yuvarlak seçim düğmeleri.
- **Harita:** OpenStreetMap zemini, duruma göre renkli iğneler, sağ altta yuvarlak düğmeler.
- **Personel ana sayfası:** Selamlama, bekleyen iş kartı, durum şeridi, son işlemler.

## 7. Duyarlı Tasarım ve Erişilebilirlik

- Ana sayfanın kaydırmadan sığması iPhone 17 Pro, Samsung Galaxy A34 ve Galaxy S serisi ölçüleriyle test edilir.
- Kısa ekranda ve büyük yazı ayarında personel ana sayfaları daha sıkı düzene geçer.
- Çentik ve alt gezinme çubuğu için `SafeArea` kullanılır.
- Yalnızca simgeden oluşan düğmelerde açıklama, özel çizimlerde ekran okuyucu metni bulunur.
- Sistem yazıları (geri, kopyala, takvim) Türkçedir.
- Konum ya da kamera izni verilmezse ekran çalışmaya devam eder ve başka yol önerir: haritadan seçme, galeriden ekleme.
