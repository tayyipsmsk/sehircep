# 16 – Eczaneler

**Amaç:** Gündüz açık eczaneleri, mesai bitince nöbetçileri; uzaklık, arama ve yol tarifiyle göstermek.

**Bağlam:** P-7.1 deposu, P-7.2 CityStatus (nöbet), P-7.6 NearbyPlaceList. Gereksinimler: FR-8.1, FR-8.2. Giriş gerekmez.

## Promptlar

### P-16.1 – Eczaneler ekranı

```text
lib/screens/citizen/pharmacies_screen.dart – PharmaciesScreen, başlık "Eczaneler".

İçerik günün saatine göre seçilir (NowBuilder; ekran açıkken kendiliğinden değişir):
1. Nöbet sürüyorsa: CityStatus'un pharmacy durumu. Başlık "Nöbetçi eczaneler", açıklama nöbetin başlangıcı ve bitişi.
2. Değilse şu an açık eczaneler (Pharmacy.isOpen): başlık "Açık eczaneler", açıklama "{longDate} 09.00 – 19.00" (saatler clockTime ile);
   eczanelerin saatleri farklıysa yalnızca tarih. Altında not: "Nöbetçi eczaneler bugün saat 19.00 itibarıyla görünür."
3. İkisi de yoksa "Şu an açık eczane yok" ve CityStatus.emptyText.

Görünüm:
- ChannelBanner(pharmacy), 12 boşluk, AppPanel içinde ContentHeading ve NearbyPlaceList. En çok 600 genişlik.
- Üst çubukta arama düğmesi ("Eczane ara" / "Aramayı kapat"). Açılınca üstte sabit arama alanı çıkar: "Eczane adı,
  mahalle veya sokak ara", klavye açılır, görsel gizlenir. Kapanınca arama temizlenir ve liste döner.
- sample varsa "Örnek bilgidir; gerçek adres ve kurum değildir."
- Yükleniyor, hata ("Tekrar dene" okunamayan kaynakları yeniden dener) ve boş durumları vardır.

Ana sayfadaki halkanın adı "Nöbetçi Eczane" olarak kalır; menüdeki ve ekrandaki ad "Eczaneler"dir.

Simgeler: arama search_rounded, kapatma close_rounded; satırlar P-7.6 NearbyPlaceList bileşenidir.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/pharmacies_screen.dart
- const pharmaciesTitle = 'Eczaneler' → Menüdeki bölümün ve sayfanın adı.
- PharmaciesScreen() → O anda hizmet veren eczaneler: gündüz açık olanlar, mesai bitince nöbetçiler.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/16-pharmacies.md](../screens/16-pharmacies.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-16.1** Gündüz açık eczaneler, mesai bitince nöbetçiler listelenir.
- **AC-16.2** En yakın eczane üstte ve uzaklığıyla görünür.
- **AC-16.3** Arama ada ve adrese göre süzer.
- **AC-16.4** "Ara" eczanenin numarasını açar; açılamazsa numara gösterilir.
- **AC-16.5** Saati yazılmamış eczane listelenmez; dört ekran durumu vardır.
- **AC-16.6** Dar ekranda ve büyük yazıda taşma olmaz.

## Kapsam Dışı

İlaç stoğu ve reçete işlemleri.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-16.1 | `lib/screens/citizen/pharmacies_screen.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/nearby_places_test.dart`

- AC-16.2 Yol tarifi seçilen eczanenin konumuna açılır
- AC-16.6 {gündüz/gece} liste dar ekranda ve büyük yazıda taşmaz

`test/pharmacies_screen_test.dart`

- AC-16.1 Gündüz açık eczaneler, mesai bitince nöbetçiler listelenir
- AC-16.1 Pazar günü yalnızca o gün açık olan eczane listelenir
- AC-16.2 Gündüz de en yakın eczane üstte, uzaklığıyla görünür
- AC-16.3 Arama düğmesi ada ve adrese göre süzer, kapanınca liste döner
- AC-16.4 Ara düğmesi eczanenin numarasını açar
- AC-16.5 Eczane belgesi okunur, saati yazılmamış belge listelenmez
- AC-16.6 Gündüz listesi ve arama dar ekranda, büyük yazıda taşmaz
