# 01 – Proje Genel Bakış

| | |
|---|---|
| **Proje** | ŞehirCep – Akıllı Şehir ve Belediye Hizmetleri Mobil Uygulaması |
| **Alan** | Akıllı şehir ve belediye hizmetleri |
| **Platform** | Android ve iOS |
| **Teknoloji** | Flutter, Firebase Authentication, Cloud Firestore |
| **Yöntem** | PDD (Prompt Driven Development) |

## 1. Amaç

Vatandaş ile belediye arasındaki iletişimi tek bir mobil uygulamada toplamak. Vatandaş, şehirde gördüğü altyapı ve çevre sorunlarını fotoğraf ve konumla bildirir. Bildirim sorumlu birime düşer, birim işi saha ekibine verir ve çözüm süreci uçtan uca izlenir.

## 2. Problem

- Vatandaş arıza ve şikâyetlerini farklı kanallardan (telefon, web formu, beyaz masa) iletmek zorunda kalıyor.
- Bildirimin hangi aşamada olduğu vatandaşa görünmüyor.
- Aynı soruna dair mükerrer bildirimler birikiyor.
- Belediye tarafında talebi ekibe atama ve izleme süreci dağınık.
- Ulaşım, nöbetçi eczane, kesinti gibi günlük bilgiler ayrı ayrı yerlerde aranıyor.

## 3. Çözüm

| Problem | ŞehirCep'in çözümü |
|---|---|
| Dağınık başvuru kanalları | Fotoğraf, konum ve kategoriyle üç adımda bildirim |
| Görünmeyen süreç | Her aşamada güncellenen süreç takibi ve uygulama içi bildirim |
| Mükerrer kayıt | 150 metre içindeki aynı kategoriden açık bildirimi gösterip desteklemeyi önerme |
| Dağınık iş takibi | Her role ayrı panel, atama ve onay akışı, değiştirilemeyen işlem geçmişi |
| Ayrı yerlerdeki bilgiler | Ulaşım, eczane, kesinti, haber ve kent rehberi tek uygulamada |

## 4. Kullanıcı Rolleri

| Rol | Sorumluluk |
|---|---|
| **Vatandaş** | Arıza bildirir, bildirimleri destekler, kayıtlarını izler, cenaze duyurusu yayımlar, ulaşım kartını ve profilini yönetir |
| **Birim Yöneticisi** | Kendi biriminin taleplerini ekibe atar, biten işi onaylar ya da düzeltme notuyla geri gönderir |
| **Saha Ekibi** | Ekibine atanan görevi başlatır, not ve isteğe bağlı fotoğrafla onaya gönderir |
| **Sistem Yöneticisi** | Kullanıcı, rol, yetki ve birimleri yönetir; tüm talepleri görür, atar ve onaylar; yanlış ya da uygunsuz cenaze duyurusunu kaldırır |
| **Gözlemci** | Tüm talepleri, raporları ve istatistikleri yalnızca görüntüler |

- **Misafir** bir rol değildir; giriş yapmadan herkese açık bilgileri görür.
- Kayıt ekranından yalnızca Vatandaş hesabı açılır. Personel hesabını Sistem Yöneticisi oluşturur.

Yetkilerin tamamı [06 – Kimlik ve Yetki](06-authentication-authorization.md) belgesindedir.

## 5. Modüller

| # | Modül | Kapsam |
|---|---|---|
| 1 | Kimlik doğrulama | Kayıt, giriş, çıkış, şifre sıfırlama, misafir girişi |
| 2 | Arıza bildirimi | Fotoğraf, konum, kategori, açıklama, benzer bildirim uyarısı |
| 3 | Harita ve talep takibi | Bildirim haritası, destekleme, İşlemlerim, süreç adımları |
| 4 | Talep yönetimi | Atama, onay, geri gönderme, işlem geçmişi |
| 5 | Saha görevleri | Görev listesi, görevi başlatma, onaya gönderme |
| 6 | Cenaze hizmetleri | Vefat bildirimi, cenaze programı, Cenaze Duyuruları, mezar yeri sorgulama, Cenaze Hizmetleri Hattı |
| 7 | Ulaşım | Hatlar, duraklar, varış süreleri, ulaşım kartı |
| 8 | Eczaneler | Gündüz açık olanlar ve nöbetçiler, arama, uzaklık, yol tarifi |
| 9 | Şehir bilgileri | Durumlar, Şehirdeki Gelişmeler, Kent Rehberi, Şehrimizi Keşfet, Tesisler, acil toplanma alanları, hava durumu ve kurlar |
| 10 | Bildirimler | Talepteki gelişmeler için uygulama içi bildirimler |
| 11 | Profil ve ayarlar | Kişisel bilgiler, profil fotoğrafı, şifre, bildirim tercihleri, yardım |
| 12 | Yönetim ve raporlar | Kullanıcı, rol, yetki ve birim yönetimi; Gözlemci raporları |

Her modülün verisi, ekranları ve kuralları [Modül Belgeleri](modules/README.md) klasöründedir. Ana sayfa, kullanıcı yönetimi, rol yönetimi ve raporlar orada ayrı belgelerdir.

## 6. Kapsam Sınırları

- **Ödeme:** Ulaşım kartına yükleme deneme amaçlıdır; gerçek ödeme alınmaz.
- **Şehir içeriği:** Haber, durum, eczane, durak ve yer bilgileri uygulamada yalnızca okunur, Firebase konsolundan yönetilir.
- **Otobüs konumları:** Araç takip cihazından değil, sefer saatlerinden hesaplanır.
- **Bildirimler:** Uygulama içindedir.
- **Örnek veri:** Durak, mezarlık ve gezilecek yer konumları Ankara'dandır. Hatlar, sefer saatleri, eczaneler, haberler ve hazır mezar kayıtları örnektir.

## 7. Terimler

| Terim | Anlamı |
|---|---|
| Bildirim / talep | Vatandaşın gönderdiği arıza kaydı; personel ekranlarında "talep" ya da "görev" olarak görünür |
| Birim | Talepten sorumlu belediye müdürlüğü; saha ekibi de birimin adını taşır |
| Durum | Ana sayfadaki halkalarda yayımlanan kısa süreli bilgi |
| Duyuru | Vefat bildiriminin herkese açık hâli; Cenaze Duyuruları'nda listelenir |
