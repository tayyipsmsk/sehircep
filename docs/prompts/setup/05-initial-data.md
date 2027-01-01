# 05 – Başlangıç Verisi

**Amaç:** Uygulamanın ilk açılışta çalışması için gereken birim, yetki, kategori, ulaşım ve şehir içeriğini Firestore'a yazan betiği üretmek.

**Bağlam:** P-4.x koleksiyonları. Veri uygulamanın içine gömülmez; uygulama her şeyi Firestore'dan okur.

## Promptlar

### P-5.1 – Betik

```text
tool/firebase/ klasöründe Node.js (ES modülleri) projesi oluştur: firebase-admin ^14.7.0; geliştirme için
@firebase/rules-unit-testing ^6.0.0 ve firebase ^13.5.1.
npm betikleri: seed başlangıç verisini yazar (seed.mjs), test:rules kural testlerini çalıştırır (node'un kendi test aracıyla
firestore_rules.test.mjs).

Seed betiği:
- FIRESTORE_EMULATOR_HOST tanımlıysa öykünücüye, değilse GOOGLE_APPLICATION_CREDENTIALS anahtarıyla canlı projeye
  yazar. Anahtar dosyası depo dışında durur.
- Yalnızca eksik belgeyi oluşturur (create); var olana dokunmaz. Böylece yöneticinin değişiklikleri korunur ve
  betik tekrar çalıştırılabilir.
- latitude ve longitude alanlarını GeoPoint'e çevirip location adıyla yazar.
- Zaman alanlarını betik ekler: departments.createdAt ve roles.updatedAt sunucu saati.
Veriyi dört dosyaya ayır. Dışa aktarım adları (testler bu dosyaları okur):
- base_data.mjs: departments (id, name), rolePermissions (rol adına göre yetki adları), reportCategories (id, name,
  description, departmentId). Her birim ve kategori tek satırda, alanlar bu sırayla ve değerler tek tırnakla yazılır; order
  alanı satırlara yazılmaz, dizideki sıraya göre 1'den başlayarak sonradan eklenir. Testler bu dosyayı metin olarak da okur.
- city_data.mjs: cemeteries (id, name, address, latitude, longitude), placeIn(cemetery, {north, east}), searchKey, searchKeys,
  graves, transitStops, transitLines (id, number, name, headwayMinutes, firstDeparture, lastDeparture, stops; stops
  öğelerinde stopId ve minutes).
- content_data.mjs: news, pharmacies, dutyRosters, helpArticles
- place_data.mjs: cityPlaces
details alanı, label ve value taşıyan haritaların dizisidir. Durumlardaki places ve nöbet çizelgesindeki pharmacies alanı
name, address, phone, latitude ve longitude taşıyan haritaların dizisidir.
```

### P-5.2 – Birimler, rol yetkileri, kategoriler

```text
departments (belge kimliği, name, order):
| fen-isleri | Fen İşleri | 1 |
| elektrik-aydinlatma | Elektrik ve Aydınlatma | 2 |
| temizlik-isleri | Temizlik İşleri | 3 |
| su-kanalizasyon | Su ve Kanalizasyon | 4 |
| park-bahceler | Park ve Bahçeler | 5 |
| veteriner-isleri | Veteriner İşleri | 6 |

roles (belge kimliği rol adı, permissions):
| systemAdmin | viewAllTickets, assignTickets, reviewTickets, viewStatistics, manageUsers, manageRoles, manageDepartments, manageNotices |
| unitManager | viewDepartmentTickets, assignTickets, reviewTickets, viewStatistics |
| fieldTeam | viewTeamTasks, workOnTasks |
| citizen | createRequests, supportReports |
| observer | viewAllTickets, viewStatistics |

report_categories (belge kimliği, name, description, departmentId, order):
| yol-kaldirim | Yol & Kaldırım | Çukur, kırık kaldırım | fen-isleri | 1 |
| aydinlatma | Aydınlatma | Yanmayan sokak lambası | elektrik-aydinlatma | 2 |
| cop-temizlik | Çöp & Temizlik | Taşan konteyner | temizlik-isleri | 3 |
| su-kanal | Su & Kanal | Su kaçağı, tıkalı rögar | su-kanalizasyon | 4 |
| park-bahce | Park & Bahçe | Kırık bank, ağaç bakımı | park-bahceler | 5 |
| sokak-hayvani | Sokak Hayvanı | Yaralı veya hasta hayvan | veteriner-isleri | 6 |

Rol yetkileri uygulamadaki AccessControl varsayılanlarıyla (P-6.3) aynı olmalı; bunu bir test denetlesin.
```

### P-5.3 – Mezarlıklar, duraklar, hatlar

```text
cemeteries (name, address, location):
| cebeci-asri | Cebeci Asri Mezarlığı | Gültepe Mahallesi, Altındağ | 39.94925, 32.88958 |
| karsiyaka | Karşıyaka Mezarlığı | Karşıyaka, Yenimahalle | 39.99979, 32.78905 |

graves: aramanın denenmesi için 8 kurgusal kayıt. Konum, mezarlık merkezine göre kuzey/doğu metresinden hesaplanır
(placeIn: enlem + kuzey/111320, boylam + doğu/(111320·cos enlem)). burialDate o günün 12.00'si (+03:00); cemetery
mezarlığın adı; searchKeys, searchPrefixes ile aynı kuralla üretilir (2–15 harflik önekler):
| id | name | cemeteryId | tarih | kuzey m | doğu m |
| ornek-mezar-01 | Ahmet Örnek | cebeci-asri | 2019-03-14 | 180 | -90 |
| ornek-mezar-02 | Ayşe Örnek | cebeci-asri | 2016-06-27 | -140 | 60 |
| ornek-mezar-03 | Mehmet Ali Örnek | karsiyaka | 2021-11-02 | 320 | -210 |
| ornek-mezar-04 | Fatma Örnek | karsiyaka | 2024-01-08 | -260 | 150 |
| ornek-mezar-05 | İsmail Örnek | cebeci-asri | 2009-09-19 | 60 | 170 |
| ornek-mezar-06 | Gülsüm Örnek | karsiyaka | 2022-05-30 | 90 | 280 |
| ornek-mezar-07 | Mehmet Örnek | cebeci-asri | 2013-12-11 | -250 | -40 |
| ornek-mezar-08 | Hatice Örnek | karsiyaka | 2025-08-23 | -80 | -330 |

transit_stops (belge kimliği, name, location):
| akkopru | Akköprü | 39.95159, 32.83417 |
| asti | AŞTİ | 39.91825, 32.81437 |
| bahcelievler | Bahçelievler | 39.93113, 32.81996 |
| besevler | Beşevler | 39.93265, 32.82888 |
| bilkent | Bilkent | 39.90755, 32.7654 |
| demirtepe | Demirtepe | 39.92572, 32.84769 |
| dikimevi | Dikimevi | 39.93259, 32.87802 |
| etlik-sehir-hastanesi | Etlik Şehir Hastanesi | 39.96153, 32.82914 |
| kizilay | Kızılay | 39.92054, 32.85395 |
| kolej | Kolej | 39.92342, 32.86144 |
| kugulu-park | Kuğulu Park | 39.90181, 32.85983 |
| kurtulus | Kurtuluş | 39.92831, 32.86844 |
| milli-kutuphane | Millî Kütüphane | 39.91523, 32.82722 |
| necatibey | Necatibey | 39.9151, 32.84439 |
| sihhiye | Sıhhiye | 39.92816, 32.85508 |
| sogutozu | Söğütözü | 39.91064, 32.80812 |
| ulus | Ulus | 39.93922, 32.85067 |
| yenimahalle | Yenimahalle | 39.96191, 32.80454 |

transit_lines (belge kimliği hat numarası). Durakların yanındaki sayı, kalkıştan sonra geçen dakikadır:
101 Ulus – Bahçelievler – 06.30–23.00, 15 dakikada bir
    ulus 0 → sihhiye 5 → kizilay 9 → demirtepe 12 → besevler 17 → bahcelievler 20
102 Kızılay – Bilkent – 06.45–22.45, 20 dakikada bir
    kizilay 0 → necatibey 3 → milli-kutuphane 7 → sogutozu 12 → bilkent 21
103 Dikimevi – AŞTİ – 06.00–23.30, 10 dakikada bir
    dikimevi 0 → kurtulus 4 → kolej 7 → kizilay 10 → demirtepe 13 → besevler 18 → asti 25
104 Kuğulu Park – Etlik Şehir Hastanesi – 07.00–22.00, 30 dakikada bir
    kugulu-park 0 → kizilay 7 → sihhiye 10 → ulus 15 → akkopru 21 → etlik-sehir-hastanesi 26
105 Ulus – Yenimahalle – 06.15–23.15, 12 dakikada bir
    ulus 0 → akkopru 7 → yenimahalle 15
```

### P-5.4 – Haberler, eczaneler, yardım soruları

```text
news: şehrin olumlu gelişmeleri ve etkinlikleri; kesinti ve yol çalışması haber değildir. Hepsi sample: true.
- yeni-kopru · project · görsel bridge · publishedAt 2026-12-24 10.00
  Başlık: Yeni köprü ulaşıma açılıyor
  Özet: Şehrin iki yakasını bağlayan köprüde çalışmalar tamamlandı; açılış cumartesi günü yapılacak.
  Metin: Köprü, iki yaka arasındaki yolculuğu kısaltacak ve şehir merkezindeki trafiği azaltacak. Köprüde iki yönlü araç yolu, bisiklet yolu ve engelsiz yaya yolu bulunuyor. ¶ Açılıştan sonra bazı otobüs hatları köprüden geçecek. Güncel güzergâhları menüdeki Ulaşım & Akıllı Durak bölümünden izleyebilirsiniz.
  Bilgiler: Yer: Örnek Köprü; Açılış: Cumartesi 14.00; Uzunluk: 420 metre
- yeni-hastane · project · görsel hospital · publishedAt 2026-12-24 09.30
  Başlık: Yeni şehir hastanesi hasta kabulüne başladı
  Özet: Acil servis ve poliklinikler hizmette; diğer bölümler sırayla açılacak.
  Metin: Yeni hastanede acil servis 24 saat, poliklinikler hafta içi hizmet veriyor. Yataklı bölümler önümüzdeki haftalarda sırayla açılacak. ¶ Hastaneye ulaşım için otobüs seferleri artırıldı ve girişe engelsiz bir durak yapıldı.
  Bilgiler: Yer: Örnek Şehir Hastanesi; Saat: Acil servis 24 saat açık
- acik-hava-konseri · event · görsel concert · publishedAt 2026-12-24 09.00
  Başlık: Kent Meydanı’nda açık hava konseri
  Özet: Sevilen halk ezgileri cumartesi akşamı meydanda; konser herkese açık ve ücretsiz.
  Metin: Şehrin müzisyenleri cumartesi akşamı Kent Meydanı’nda buluşuyor. Konserde sevilen halk ezgileri ve yöre türküleri seslendirilecek. ¶ Alana toplu taşımayla gelmenizi öneririz. Yağış olursa konser Kültür Merkezi salonunda yapılacak.
  Bilgiler: Yer: Kent Meydanı; Saat: Cumartesi 20.00; Ücret: Ücretsiz
- yenilenen-parklar · environment · görsel park · publishedAt 2026-12-23 16.30
  Başlık: Göl kenarındaki yürüyüş yolu yenilendi
  Özet: Yeni ağaçlar, oturma alanları ve aydınlatmayla park günün her saati gezilebiliyor.
  Metin: Göl çevresindeki yürüyüş yolu baştan sona yenilendi. Yol boyunca yeni fidanlar dikildi, oturma alanları ve aydınlatma eklendi. ¶ Parkta çocuk oyun alanı, bisiklet yolu ve engelsiz girişler de bulunuyor.
  Bilgiler: Yer: Örnek Göl Parkı; Saat: Her gün açık
- yeni-otobus-terminali · transport · görsel transport · publishedAt 2026-12-22 10.00
  Başlık: Yeni otobüs terminali hizmete açıldı
  Özet: Kapalı bekleme salonu ve engelsiz peronlarıyla yeni terminal yolcularını ağırlamaya başladı.
  Metin: Yeni terminalde kapalı bekleme salonu, engelsiz peronlar ve yön bulmayı kolaylaştıran bilgi ekranları bulunuyor. ¶ Hatların güzergâhlarını, sefer saatlerini ve yoldaki otobüsleri menüdeki Ulaşım & Akıllı Durak bölümünden izleyebilirsiniz.
  Bilgiler: Yer: Örnek Terminal; Saat: 06.00 – 24.00
Her haberin body alanı iki kısa paragraftır (boş satırla ayrılır). image yazılmayan haberde null'dır.

pharmacies (belge kimliği, name, address, location, phone): kurgusal sekiz eczane; opensAt 540, closesAt 1140,
weekdays [1–6], order tablodaki sıra. Pazar gününün üç nöbetçisinde weekdays [1–7]. 000 ile başlayan telefon
numaraları hiçbir aboneye ait olamaz:
| ornek | Örnek Eczanesi | Örnek Mahalle · Örnek Sokak No: 1 | 39.9203, 32.8546 | 0312 000 00 01 |
| merkez | Merkez Örnek Eczanesi | Merkez Örnek Mahallesi · Merkez Caddesi No: 2 | 39.9216, 32.8262 | 0312 000 00 02 |
| sehir | Şehir Örnek Eczanesi | Merkez Örnek · Örnek Cadde No: 3 | 39.9417, 32.8553 | 0312 000 00 03 |
| meydan | Meydan Örnek Eczanesi | Merkez Örnek · Kent Meydanı No: 4 | 39.9075, 32.8603 | 0312 000 00 04 |
| cinar | Çınar Örnek Eczanesi | Çınar Örnek Mahallesi · Çınar Sokak No: 5 | 39.933, 32.877 | 0312 000 00 05 |
| gol | Göl Örnek Eczanesi | Göl Mahallesi · Göl Sokak No: 6 | 39.9028, 32.8412 | 0312 000 00 06 |
| okul | Okul Örnek Eczanesi | Okul Mahallesi · Okul Caddesi No: 7 | 39.9282, 32.8437 | 0312 000 00 07 |
| istasyon | İstasyon Örnek Eczanesi | İstasyon Mahallesi · Gar Caddesi No: 8 | 39.9361, 32.8389 | 0312 000 00 08 |
duty_pharmacies: haftanın her günü için bir belge (pazartesi … pazar; weekday 1–7), startsAt 1140, endsAt 540,
ilk beş eczaneden sırayla dönen üçü: gün d için (0 = pazartesi) sıra numarası (d, d+1, d+2) mod 5 olanlar. Belge
kimlikleri: pazartesi, sali, carsamba, persembe, cuma, cumartesi, pazar. Hepsi sample: true.

help_articles (sırasıyla belge kimliği, question → answer; order 1'den başlar):
1. (ariza-bildirimi) Nasıl arıza bildirimi oluştururum?
   → Alt menüdeki Arıza Bildir düğmesine dokunun. Fotoğraf ve konum ekleyip kategoriyi seçin, ardından bildiriminizi gözden geçirip gönderin.
2. (talep-takibi) Talebimin durumunu nasıl takip ederim?
   → Alt menüden İşlemlerim ekranını açın. Arıza ve vefat bildirimleriniz ayrı sekmelerde, güncel durumlarıyla listelenir. Ekip görevlendirilene kadar arıza bildiriminizi ayrıntısından iptal edebilirsiniz.
3. (girissiz-kullanim) Giriş yapmadan neleri kullanabilirim?
   → Haberler, su kesintileri, nöbetçi eczaneler, kent rehberi, tesisler, harita, hatlar ve duraklar, cenaze duyuruları ve mezar yeri arama giriş yapmadan kullanılabilir. Arıza ve vefat bildirimi, talep takibi ve ulaşım kartı için giriş yapmanız gerekir.
4. (vefat-bildirimi) Bir vefatı nasıl bildiririm?
   → Menüden Cenaze Hizmetleri bölümünü açıp Vefat Bildir adımlarını izleyin; duyuru hemen yayımlanır. Nakil aracı, taziye çadırı, masa ve sandalye için Cenaze Hizmetleri Hattı’nı arayın.
5. (program-ve-mezar-yeri) Cenaze programını ve mezar yerini nasıl eklerim?
   → Cenaze Hizmetleri ekranının sonundaki Bildirdiğim Vefatlar bölümünden duyurunuzu açın; İşlemlerim ekranında da bulunur. Program belli olunca Programı Ekle düğmesiyle ekleyin; cenaze gününden itibaren Mezar Yerini Kaydet düğmesiyle mezarı haritada işaretleyin.
6. (ulasim-karti) Ulaşım kartımı nasıl eklerim?
   → Menüden Ulaşım & Akıllı Durak bölümünü açıp Ulaşım Kartım’a dokunun. Kart Ekle düğmesine basıp kartın üzerindeki 10 haneli numarayı yazın. Ardından bakiyenizi ve son işlemlerinizi görür, Bakiye Yükle ile yükleme yaparsınız. Kart sistemi deneme amaçlıdır; gerçek ödeme alınmaz.
7. (bildirim-tercihleri) Bildirim tercihlerimi nasıl değiştiririm?
   → Profil ve Ayarlar ekranındaki Bildirim Tercihleri bölümünden hangi konularda bildirim almak istediğinizi seçebilirsiniz.
```

### P-5.5 – Görülecek yerler ve tesisler

```text
city_places. Görülecek yerlerin body alanı bir ya da iki paragraflık tanıtımdır. Tesislerde body boş, image null,
sample true'dur (çalışma saatleri örnektir); görülecek yerlerde sample false. order 1'den başlayan liste sırasıdır.
- anitkabir · Anıtkabir · historic · Mebusevleri Mahallesi, Çankaya · 39.92501, 32.8369 · görsel monument
  Özet: Mustafa Kemal Atatürk’ün anıt mezarı; Aslanlı Yol, Tören Meydanı ve müzesiyle şehrin en çok ziyaret edilen yerlerinden biri.
  Metin: Anıtkabir’in yapımı 1944’te başladı ve 1953’te tamamlandı. Mimarları Emin Onat ile Orhan Arda’dır. ¶ Ziyaret Aslanlı Yol’dan başlar ve Tören Meydanı’na ulaşır. Alandaki Atatürk ve Kurtuluş Savaşı Müzesi’nde Atatürk’ün kişisel eşyaları sergilenir.
  Bilgiler: Öne Çıkanlar: Aslanlı Yol, Mozole, müze; Ücret: Ücretsiz
- ankara-kalesi · Ankara Kalesi · historic · Kale Mahallesi, Altındağ · 39.94149, 32.86543 · görsel castle
  Özet: Şehre tepeden bakan surlar, dar sokaklar ve eski Ankara evleri.
  Metin: İlk yapım tarihi kesin bilinmeyen kale Roma, Bizans, Selçuklu ve Osmanlı dönemlerinde onarılarak kullanıldı. ¶ İç kalenin sokaklarında eski evler, el sanatları dükkânları ve küçük lokantalar bulunur. Surlardan şehrin manzarası, en güzel gün batımında izlenir.
  Bilgiler: Öne Çıkanlar: Şehir manzarası, eski evler; Ücret: Ücretsiz
- anadolu-medeniyetleri-muzesi · Anadolu Medeniyetleri Müzesi · museum · Kale Mahallesi, Altındağ · 39.93795, 32.86176 · görsel museum
  Özet: Anadolu’nun binlerce yıllık geçmişini anlatan eserler, iki Osmanlı yapısında sergileniyor.
  Metin: Müze, Mahmut Paşa Bedesteni ile Kurşunlu Han’da yer alır. Paleolitik Çağ’dan başlayan eserler dönem dönem sergilenir. ¶ Müze 1997’de Avrupa’da Yılın Müzesi seçildi. Ankara Kalesi’ne yürüyüş uzaklığındadır; ikisi aynı gün gezilebilir.
  Bilgiler: Öne Çıkanlar: Hitit eserleri, Çatalhöyük buluntuları
- hamamonu · Hamamönü · historic · Hacettepe Mahallesi, Altındağ · 39.93347, 32.86608 · görsel streets
  Özet: Restore edilmiş Ankara evleri arasında el sanatları, kahve ve yöresel lezzetler.
  Metin: Cumbalı evlerin sıralandığı sokaklar yürüyerek gezilir. Evlerin bir bölümü bugün kafe, el sanatları dükkânı ve kültür evi olarak kullanılıyor.
  Bilgiler: Öne Çıkanlar: Tarihi evler, el sanatları; Ücret: Ücretsiz
- haci-bayram-veli-camii · Hacı Bayram Veli Camii · historic · Hacı Bayram Mahallesi, Altındağ · 39.94435, 32.85791 · görsel mosque
  Özet: 15. yüzyıldan kalan cami, Roma döneminin Augustus Tapınağı ile yan yana.
  Metin: Cami, Hacı Bayram Veli’nin türbesiyle birlikte şehrin en eski meydanlarından birindedir. Hemen yanındaki Augustus Tapınağı’nın duvarlarında İmparator Augustus’un yaptıklarını anlatan yazıt bulunur.
  Bilgiler: Öne Çıkanlar: Türbe, Augustus Tapınağı; Ücret: Ücretsiz
- kugulu-park · Kuğulu Park · park · Çankaya Mahallesi, Çankaya · 39.90185, 32.86022 · görsel swans
  Özet: Adını göletindeki kuğulardan alan, şehrin ortasında küçük bir mola yeri.
  Metin: Park, Tunalı Hilmi Caddesi’nin başındadır. Göletteki kuğular ve ördekler çocukların gözdesidir; çevresinde kafeler ve mağazalar bulunur.
  Bilgiler: Öne Çıkanlar: Kuğular, gölet; Ücret: Ücretsiz
- genclik-parki · Gençlik Parkı · park · Hacı Bayram Mahallesi, Altındağ · 39.93725, 32.84961 · görsel park
  Özet: Büyük havuzu ve yürüyüş yollarıyla 1943’ten beri şehrin buluşma yeri.
  Metin: Ulus ile gar arasındaki park, geniş havuzu ve ağaçlı yollarıyla bilinir. Akşamları ışıklandırılan havuzun çevresi yürüyüş için uygundur.
  Bilgiler: Öne Çıkanlar: Büyük havuz, yürüyüş yolları; Ücret: Ücretsiz
- adnan-otuken-kutuphanesi · Adnan Ötüken İl Halk Kütüphanesi · library · Namık Kemal Mahallesi, Çankaya · 39.91962, 32.85079
  Özet: Ödünç kitap ve çalışma salonları.
  Bilgiler: Saat: Her gün 09.00 – 23.00; Hizmetler: Ödünç kitap, çalışma salonu; Ücret: Ücretsiz
- milli-kutuphane · Millî Kütüphane · library · Yukarı Bahçelievler Mahallesi, Çankaya · 39.9162, 32.82664
  Özet: Araştırma ve ders çalışma salonları.
  Bilgiler: Saat: Her gün 09.00 – 23.00; Hizmetler: Okuma ve araştırma salonları
- selim-sirri-tarcan-spor-salonu · Selim Sırrı Tarcan Spor Salonu · sports · Hacı Bayram Mahallesi, Altındağ · 39.93467, 32.84893
  Özet: Voleybol ve salon sporları karşılaşmaları.
  Bilgiler: Saat: Her gün 08.00 – 22.00; Hizmetler: Salon sporları, tribün
- ankara-spor-salonu · Ankara Spor Salonu · sports · Hacı Bayram Mahallesi, Altındağ · 39.93792, 32.84391
  Özet: Basketbol karşılaşmaları ve büyük salon etkinlikleri.
  Bilgiler: Saat: Etkinlik günlerinde açık; Hizmetler: Basketbol, salon etkinlikleri
- dogan-tasdelen-csm · Doğan Taşdelen Çağdaş Sanatlar Merkezi · culture · Kavaklıdere Mahallesi, Çankaya · 39.90863, 32.85755
  Özet: Sergiler, söyleşiler ve gösteriler.
  Bilgiler: Saat: Pazartesi dışında 10.00 – 19.00; Hizmetler: Sergi salonları, etkinlikler
- zubeyde-hanim-genclik-merkezi · Zübeyde Hanım Gençlik Merkezi · youth · Zübeyde Hanım Mahallesi, Altındağ · 39.95034, 32.84544
  Özet: Gençler için kurslar, atölyeler ve çalışma alanı.
  Bilgiler: Saat: Hafta içi 09.00 – 18.00; Hizmetler: Kurslar, atölyeler
```

### P-5.6 – Kısa süreli durumlar ve ilk yönetici

```text
city_stories belgeleri Firebase konsolundan eklenir: channel (outage, power, roadwork, assembly), headline,
description, details, places, publishedAt, isteğe bağlı expiresAt. Belge yokken ana sayfada halka görünmez.

Uygulama kendisi yönetici oluşturamaz. İlk Sistem Yöneticisi konsoldan açılır:
1. Authentication → Add user (e-posta ve geçici şifre).
2. Firestore → users/{uid}: name, email, role "systemAdmin", departmentId null, active true, phone "", district "",
   notificationPrefs, createdAt, updatedAt.
Sonraki personel hesaplarını uygulamadan bu yönetici açar (P-18.2).
```

## Kabul Kriterleri

- **AC-5.1** Betikteki birimler ve rol yetkileri uygulamadaki varsayılanlarla aynıdır.
- **AC-5.2** Haberlerde kesinti, yol çalışması ve görülecek yer bulunmaz.
- **AC-5.3** Betik ikinci kez çalışınca var olan belgeler değişmez.
- **AC-5.4** Kurgusal içerik `sample: true` ile işaretlidir ve ekranda örnek bilgi olarak belirtilir.

## Kapsam Dışı

Uygulama içinden içerik yönetimi. Şehir içeriği Firebase konsolundan yönetilir.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-5.1 | `tool/firebase/package.json` |
| P-5.2 | `tool/firebase/base_data.mjs` |
| P-5.3 | `tool/firebase/city_data.mjs` |
| P-5.4 | `tool/firebase/content_data.mjs` |
| P-5.5 | `tool/firebase/place_data.mjs` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/city_status_test.dart`

- AC-5.2 Kesinti, yol çalışması ve görülecek yerler haberlerde yer almaz

`test/organization_test.dart`

- AC-5.1 başlangıç verisi betiği uygulamadaki varsayılanlarla aynıdır
