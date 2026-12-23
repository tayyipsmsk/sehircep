# 01 – Proje Genel Bakış

## 1. Proje Adı
**ŞehirCep** – Akıllı Şehir ve Belediye Hizmetleri Mobil Uygulaması

## 2. Amaç
Vatandaşlar ile belediye arasındaki iletişimi tek bir mobil uygulamada toplamak. Vatandaş, şehirde gördüğü altyapı ve çevre sorunlarını fotoğraf ve konumla bildirir. Belediye bu bildirimleri ilgili saha ekibine yönlendirir. Çözüm süreci uçtan uca, şeffaf biçimde takip edilir.

## 3. Problem
- Vatandaşlar arıza ve şikâyetlerini iletmek için farklı kanallar (telefon, web formu, beyaz masa) kullanmak zorunda kalıyor.
- Bildirimin hangi aşamada olduğu vatandaşa görünmüyor.
- Aynı soruna dair mükerrer bildirimler birikiyor.
- Belediye tarafında talepleri ekiplere atama ve takip etme süreci dağınık.

## 4. Çözüm Yaklaşımı
- **Arıza bildirimi:** Fotoğraf, GPS konumu ve kategori ile hızlı bildirim. Yakındaki (yaklaşık 40 m) aynı sorunlar için yeni kayıt yerine mevcut bildirimi destekleme (upvote).
- **Vefat bildirimi:** Ailenin bildirimi onay beklemeden vefat ilanı olarak yayımlanır; eş dost cenaze namazının saatini ve yerini görür. Program henüz belli değilse vatandaş sonradan ekler, defin sonrası mezar yerini haritada işaretler. Nakil aracı, taziye çadırı, masa ve sandalye telefonla istenir.
- **Görev yönetimi:** Yönetici talepleri saha ekiplerine atar. Saha ekibi işi yürütür ve kanıt fotoğrafı ekler. Yönetici kalite kontrolünden sonra talebi kapatır.
- **Bilgilendirme modülleri:** Duyurular, planlı kesintiler, nöbetçi eczaneler, acil toplanma alanları ve ulaşım bilgileri.

## 5. Kullanıcı Rolleri

| Rol | Temel Yetkiler |
|---|---|
| **Vatandaş** | Kayıt olma ve giriş, talep oluşturma, kendi taleplerini görme, bildirim destekleme, duyuruları görüntüleme, profil yönetimi |
| **Yönetici** | Tüm talepleri görme, talepleri saha ekiplerine atama, durum güncelleme, kalite kontrol ve kapatma, duyuru/haber yönetimi, personel ve rol yönetimi, istatistikleri görüntüleme |
| **Saha Ekibi** | Kendisine atanan görevleri görme, görev durumunu güncelleme, not ve kanıt fotoğrafı ekleme |

> Rol listesi ve detaylı yetki matrisi `06-authentication-authorization.md` dosyasında tanımlanacaktır.

## 6. Modüller

| # | Modül | Kapsam |
|---|---|---|
| 1 | Kimlik Doğrulama | Kayıt, giriş, çıkış, oturum yönetimi |
| 2 | Arıza ve Talep Bildirimi | Kategori seçimi, fotoğraf, konum, açıklama, destekleme |
| 3 | Talep Takibi | Taleplerim listesi, detay, durum zaman çizelgesi |
| 4 | Saha Görev Yönetimi | Atama, görev listesi, durum güncelleme, kanıt yükleme |
| 5 | Kalite Kontrol | Tamamlanan işlerin yönetici onayı |
| 6 | Cenaze ve Defin Hizmetleri | Vefat bildirimi, cenaze programı, vefat ilanları, mezar yeri sorgulama, Cenaze Hizmetleri Hattı |
| 7 | Duyurular ve Kesintiler | Haber, planlı su/elektrik/yol kesintileri |
| 8 | Bildirimler | Talep durum değişikliği ve duyuru bildirimleri |
| 9 | Ulaşım | Hatlar, duraklar, ulaşım kartı |
| 10 | Kent Bilgi | Nöbetçi eczaneler, acil toplanma alanları |
| 11 | Profil ve Ayarlar | Kullanıcı bilgileri, tercihler |
| 12 | Yönetim Paneli | Dashboard, istatistikler, personel ve rol yönetimi |

## 7. Talep Kategorileri

**A. Saha ve Altyapı Arıza Bildirimleri** (haritada görünür, destek alabilir)
- Yol, Kaldırım ve Ulaşım: yol çukuru, kırık kaldırım, bozuk engelli rampası, devrilmiş trafik levhası
- Aydınlatma ve Elektrik: yanmayan sokak lambası, açık elektrik/sigorta panosu
- Çevre ve Temizlik: taşmış çöp konteyneri, kaçak moloz/atık dökümü, ilaçlama talebi
- Su ve Kanalizasyon: kırık/açık rögar kapağı, patlak su borusu, tıkalı yağmur mazgalı
- Park ve Yeşil Alan: kırık bank/oyun grubu, devrilme tehlikesi olan ağaç dalı
- Sokak Hayvanları: yaralı/hasta hayvan ihbarı, besleme odağı veya kulübe talebi

**B. Vefat Bildirimleri** (herkese açık vefat ilanı, haritada görünmez)
- İlanda bildirenin adı ve telefonu yer almaz; programı ve mezar yerini yalnızca bildiren vatandaş ekler
- Yanlış ya da uygunsuz ilanı Sistem Yöneticisi de kaldırabilir

## 8. Talep Yaşam Döngüsü

```
Alındı → Atandı → İşlemde → Onay Bekliyor → Tamamlandı
                                  ↘ (reddedilirse) İşlemde
```

## 9. Teknik Çerçeve
- **Mobil:** Flutter (Dart), Android ve iOS
- **Backend:** Firebase (Authentication, Cloud Firestore, Storage, Cloud Messaging)
- **Güvenlik:** Rol tabanlı erişim, uygulama tarafında ekran/menü kontrolü ve Firestore Security Rules ile backend tarafında zorunlu yetkilendirme
- **Geliştirme yöntemi:** PDD (Prompt Driven Development)

## 10. Proje Gereksinimleriyle Eşleşme

| Gereksinim | Karşılandığı yer |
|---|---|
| En az 15 tablo/koleksiyon | `04-database-design.md` |
| En az 15 ekran | `05-ui-ux-guidelines.md` |
| Online backend | Firebase |
| Authentication ve Authorization | `06-authentication-authorization.md` |
| Çoklu rol | Vatandaş, Yönetici, Saha Ekibi |
| Android/iOS | Flutter |
| PDD dokümantasyonu | `docs/` klasörü |

## 11. Mevcut Durum
Uygulamanın arayüz prototipi tamamlanmıştır. Vatandaş, yönetici ve saha ekibi akışları demo verilerle çalışmaktadır. Sonraki aşamada PDD dokümanları tamamlanacak ve Firebase entegrasyonu yapılacaktır.
