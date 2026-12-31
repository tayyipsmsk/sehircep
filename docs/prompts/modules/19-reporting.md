# 19 – İzleme ve Raporlar (Gözlemci)

**Amaç:** Gözlemcinin bütün birimlerdeki talepleri ve dağılımlarını, hiçbir şeyi değiştirmeden izlemesini sağlamak.

**Bağlam:** P-11.1 talep havuzu, P-11.2 iskelet, P-11.3 liste, P-11.4 ayrıntı. Gereksinim: FR-10.5. Gözlemci cenaze kayıtlarını görmez.

## Promptlar

### P-19.1 – Gözlemci paneli

```text
lib/screens/observer/observer_panel.dart – ObserverPanel({user, onLogout}). Sekmeler: "Ana sayfa", "Raporlar"
(bar_chart_rounded; yalnızca viewStatistics yetkisi varsa), "Talepler" ("Tüm birimlerdeki talepler · yalnızca
görüntüleme"), "Hesabım". Yetki panel açıkken değişirse açık sekme korunur.

Ana sayfa:
- StaffGreeting; rozet visibility_outlined "Tüm birimler" / "İzleme alanınız".
- viewStatistics varsa StaffHighlightCard (insights_rounded) "Belediye genelinde {n} talep" (yoksa "Henüz talep
  bulunmuyor") / "Tüm birimler · yalnızca görüntüleme"; kutular "Açık Talep" ve "Tamamlanan".
- StaffStatusStrip "Açık talep aşamaları": Bekleyen, Atanan, İşlemde, Onayda; her biri o durumun listesini açar.
- "Son İşlemler" ve "Tüm Talepler"; boşken "Henüz işlem bulunmuyor." Kısa ekran eşiği 700, davranış P-11.3 gibi.
Kayıt ManagerTicketDetail ile açılır; yetki olmadığı için işlem düğmesi çıkmaz.
viewStatistics yoksa hem özet kartı hem aşama şeridi gizlenir. Açılan listelerin başlıkları: "Açık Talepler", "Tamamlanan";
aşama şeridinden açılanda operationStatusLabel ("Atama Bekliyor", "Ekibe Atandı", "İşlemde", "Onay Bekliyor"). Açık talep: completed dışındaki bütün talepler.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/observer/observer_panel.dart
- ObserverPanel({required AppUser user, required ValueChanged<BuildContext> onLogout}) → Gözlemcinin paneli.
```

### P-19.2 – Raporlar

```text
lib/screens/observer/observer_reports_view.dart – ObserverReportsView({user, tickets}): "Raporlar" 24/w800, "Belediye
genelindeki taleplerin dağılımı". Üç kart (card, yarıçap 16, dolgu 12,12,8,6; başlık 13.5/w800, sağda toplam 12/w600):
1. "Süreç durumu" (timeline_rounded, "{n} talep"): 12 kalınlıkta, yarıçap 6, 2 aralıklı yığın çubuk; altında beş süreç adımı
   (P-11.2 adları ve renkleri; iptal edilenler sayılmaz), sayı ve yüzde ("%25", yuvarlanır).
2. "Birimlere göre açık talepler" (account_tree_outlined, "{n} açık"): bütün birimler çoktan aza, eşitlikte listedeki
   sırayla; en yoğuna oranlı 8 kalınlıkta çubuk.
3. "Kategorilere göre talepler" (category_outlined, "{n} kategori"): çoktan aza; boşken "Henüz talep bulunmuyor."
Satır: ad 13/w600, sayı 14/w800, ok. Dokununca süzülmüş liste açılır (birimde yalnızca açık talepler).
Not: "Raporlar, taleplerin güncel durumundan anlık hesaplanır."
Açılan listenin başlığı satırın adıdır (operationStatusLabel, birim ya da kategori adı). Birim listesi
OrganizationStore.departments'taki bütün birimlerle (0 olanlar da) başlar; her açık talep (completed dışındakiler) responsibleDepartment adıyla sayılır, listede olmayan ad sona eklenir.
Eşitlikte ilk görülme sırası korunur. Talep yokken yüzde "%0".

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/observer/observer_reports_view.dart
- ObserverReportsView({required AppUser user, required List<OperationTicket> tickets}) → Gözlemcinin "Raporlar"
  sekmesi: talepleri süreç aşamasına, birime ve kategoriye göre dağılımıyla gösterir.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/19-reporting.md](../screens/19-reporting.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-19.1** Panel belediye genelini özetler ve diğer rollerin işlemleriyle anında güncellenir.
- **AC-19.2** Raporlar süreç, birim ve kategori dağılımını doğru sayar.
- **AC-19.3** Gözlemci hiçbir kaydı değiştiremez.
- **AC-19.4** İstatistik yetkisi kapalıysa raporlar ve özet sayılar çıkmaz.

## Kapsam Dışı

Tarih aralığıyla rapor, dosya olarak dışa aktarma, geçmiş dönem karşılaştırması.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-19.1 | `lib/screens/observer/observer_panel.dart` |
| P-19.2 | `lib/screens/observer/observer_reports_view.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/access_control_test.dart`

- AC-19.3 Gözlemci talep detayında işlem butonu görmez

`test/observer_panel_test.dart`

- AC-19.1 Gözlemci selamlanır, unvanı ve belediye geneli görünür
- AC-19.1 Aşama şeridi açık talepleri sayar ve listeyi açar
- AC-19.1 Panel diğer rollerin işlemleriyle anında güncellenir
- AC-19.1 Son işlemlerden talep açılır, Tüm Talepler sekmeye gider
- AC-19.1 Panel ve raporlar küçük ekranda ve büyük yazıda taşmaz
- AC-19.2 Raporlar süreç dağılımını oranlarıyla gösterir
- AC-19.2 Raporlar birimleri en yoğundan sıralar ve birimi açar
- AC-19.2 Raporlar kategorileri sayar ve kategoriyi açar
- AC-19.3 Talepler salt okunurdur; detayda işlem düğmesi yoktur
- AC-19.3 Hesabım sekmesi yalnızca görüntüleme yetkilerini gösterir
- AC-19.4 İstatistik yetkisi kapalıysa Raporlar ve özet sayılar çıkmaz
- AC-19.4 Yetki panel açıkken değişirse açık sekme korunur
