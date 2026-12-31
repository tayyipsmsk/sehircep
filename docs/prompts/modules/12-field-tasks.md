# 12 – Saha Görevleri

**Amaç:** Saha ekibinin yalnızca kendi görevlerini görmesini, işe başlamasını, not ve fotoğrafla onaya göndermesini sağlamak.

**Bağlam:** P-11.1 talep havuzu, P-11.2 bileşenleri, P-9.1 fotoğraf servisi. Gereksinimler: FR-5.1 – FR-5.4.

## Promptlar

### P-12.1 – Saha paneli

```text
lib/screens/field/field_team_panel.dart – FieldTeamPanel({user, onLogout}). Sekmeler: "Ana sayfa", "Görevlerim"
(assignment_outlined, rozet: başlanmamış görev), "Hesabım".

Ana sayfa:
- StaffGreeting; rozet engineering_outlined, birim adı (birimi yoksa "Tüm ekipler"), "Ekibiniz".
- Sıradaki iş kartı (primaryDark → primary, 20 yarıçap; anahtar field-current): önce son işlem gören "İşlemde" görev, yoksa
  en eski atanmış görev. "Şu anki göreviniz" / "Sıradaki göreviniz" 12.5, başlık 17/w800, adres ("Adres belirtilmedi"),
  geri gönderildiyse sarı (0xFFFFE7B8) "Yönetici düzeltme istedi", beyaz düğme "Göreve Devam Et" / "Görevi İncele".
  Görev yoksa "Bekleyen göreviniz yok" / "Yeni görev atandığında burada görünecek."
- StaffStatusStrip "Görev durumu": Aktif, Onayda, Tamamlanan; her biri kendi listesini açar.
- "Son İşlemler" ve "Tüm Görevler"; boşken "Henüz görev işlemi bulunmuyor." Kısa ekran davranışı P-11.3 gibidir.
Görev yoksa odak kartı dokunulmaz. Birimi olmayan saha görevlisinin rozetinde "Tüm ekipler" yazar ama P-11.1'e göre hiçbir
bildirim izlenmediği için listesi boştur.

Simgeler: "Göreve Devam Et" arrow_forward_rounded, "Görevi İncele" assignment_outlined, düzeltme reply_rounded, görev yokken
task_alt_rounded.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/field/field_team_panel.dart
- FieldTeamPanel({required AppUser user, required ValueChanged<BuildContext> onLogout}) → Saha ekibinin paneli.
```

### P-12.2 – Görev listesi

```text
lib/screens/field/field_task_list.dart
- FieldTaskGroup değerleri ve alanları (label, title, description, emptyMessage, icon):
  | değer | label | title | description | emptyMessage | icon |
  | active | Aktif | Aktif Görevler | Başlanmayı bekleyen ve üzerinde çalışılan görevler | Yeni görev atandığında burada görünecek. | handyman_outlined |
  | approval | Onayda | Onay Bekleyen Görevler | Yönetici onayına gönderdiğiniz görevler | Onaya gönderdiğiniz görevler burada görünür. | pending_actions_outlined |
  | done | Tamamlanan | Tamamlanan Görevler | Yöneticinin onaylayarak kapattığı görevler | Onaylanan görevler burada listelenir. | task_alt_rounded |
  bool includes(OperationStatus status): active → assigned ve inProgress, approval → awaitingApproval, done → completed.
- fieldTasksFor(user): görebildiği ve ekibi atanmış talepler. fieldTaskReturned: yönetici notu var ve durum assigned ya da
  inProgress. fieldReturnColor 0xFFAD7005.
- FieldTaskListView: "{birim} ekibine atanan görevler" ("Tüm ekiplere atanan görevler"), "Görev, kategori veya adres ara",
  sayılı grup etiketleri, "{n} görev"; sıra: işlemdekiler, atananlar, onaydakiler, tamamlananlar; aynı durumda yeniden
  eskiye. Kart: kategori, başlık, adres, durum etiketi, "Düzeltme istendi", tarih.
- "Bu grupta görev yok" ya da "Görev bulunamadı" / "Aramayı değiştirmeyi deneyin."
Arama searchKey ile süzer; kartta aranan alanlar başlık, kategori ve adrestir.

FieldTaskListPage(group) aynı listeyi başlıklı ekranda, grup etiketleri olmadan açar; FieldTaskCard tek görevi gösterir;
openFieldTask(context, ticket, user) ayrıntıyı açar. Arama search_rounded, "Aramayı temizle" close_rounded; sonuç yoksa
search_off_rounded.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/field/field_task_list.dart
- const fieldReturnColor = Color(0xFFAD7005) → Yöneticinin düzeltme isteyip geri gönderdiği görevlerin vurgu rengi.
- List<OperationTicket> fieldTasksFor(AppUser user) → Kullanıcının ekibine atanmış görevler; henüz atanmamış talepler
  saha ekibine görünmez.
- bool fieldTaskReturned(OperationTicket ticket) → Yönetici düzeltme notuyla geri gönderdiyse ve görev hâlâ ekipteyse
  true.
- void openFieldTask(BuildContext context, OperationTicket ticket, AppUser user)
- FieldTaskListPage({required FieldTaskGroup group, required AppUser user}) → Ana sayfadaki "Görev durumu" şeridinden
  açılan, tek gruplu sayfa.
- FieldTaskListView({required AppUser user, FieldTaskGroup initialGroup = FieldTaskGroup.active, bool showGroupChips =
  true, String? title, String? intro}) → Aranabilir görev listesi.
        title: Verilirse listenin en üstünde büyük başlık olarak gösterilir (sekme).
        intro: Verilmezse seçili grubun açıklaması yazılır.
- FieldTaskCard({required OperationTicket ticket, required VoidCallback onTap}) → Görev kartı: tür ikonu, kategori,
  başlık, adres, durum ve tarih.
```

### P-12.3 – Görev ayrıntısı

```text
lib/screens/field/field_task_detail.dart – FieldTaskDetail({id, user}), başlık "Görev Detayı".
- Başlık kartı; geri gönderildiyse "Yönetici düzeltme istedi" ve yöneticinin notu; "Görev Bilgileri", "Fotoğraf ve Konum"
  (yol tarifiyle), "Süreç" (Görevli ekip, "Çalışma notunuz", "Yönetici notu").
- assigned iken "Görevi Başlat" → "Görev başlatıldı. Kolay gelsin!"
- inProgress iken "Yapılan Çalışma": "Onaya göndermeden önce yapılan işi kısaca yazın.", not alanı (ipucu "Örn. Hasarlı
  taşlar değiştirildi, alan temizlendi."), "Çalışma sonrası fotoğraf ekle (isteğe bağlı)"; eklenince 84'lük önizleme,
  "Çalışma sonrası fotoğraf eklendi", "Fotoğrafı kaldır".
- "Yönetici Onayına Gönder": not boşsa "Lütfen yapılan iş için kısa bir not ekleyin."; onay penceresi "Çalışma notunuz
  birim yöneticisine iletilecek. Yönetici onaylayınca görev tamamlanmış sayılır; notunuz ve fotoğrafınız vatandaşa
  gösterilir."; "Gönder" → "Görev yönetici onayına gönderildi."
- Bilgi: "Yönetici onayı bekleniyor.", "Görev tamamlandı ve yönetici tarafından onaylandı.", "Bu rolün görev üzerinde işlem
  yetkisi yok." Kayıt yoksa "Görev bulunamadı." / "Görev kaldırılmış ya da başka bir ekibe aktarılmış olabilir."
Sonuçlar ve hatalar SnackBar ile yazılır (önce hideCurrentSnackBar). Not trim edilir. Gönderim başarılıysa not ve fotoğraf
temizlenir, sayfa başa döner; başarısızsa ikisi de kalır. pickPhotoWithSheet fotoğraf
alınamazsa AppFailure fırlatır; ekran yakalar ve açıklamasını SnackBar ile yazar.

Simgeler: play_arrow_rounded (başlat), send_outlined (gönder), add_a_photo_outlined, delete_outline_rounded, reply_rounded
(düzeltme), hourglass_top_rounded (onay bekleniyor), task_alt_rounded (tamamlandı), engineering_outlined, note_alt_outlined,
search_off_rounded (bulunamadı).

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/field/field_task_detail.dart
- FieldTaskDetail({required String id, required AppUser user}) → Saha görevlisinin görev ayrıntısı.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/12-field-tasks.md](../screens/12-field-tasks.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-12.1** Ekip yalnızca kendi görevlerini görür; başlatır, notla onaya gönderir, düzeltme notunu görür.
- **AC-12.2** Not yazılmadan onaya gönderilemez; fotoğraf isteğe bağlıdır.
- **AC-12.3** Onaya gönderilen görevin notu ve fotoğrafı, yönetici onaylayınca vatandaşa görünür.

## Kapsam Dışı

Ekip içi iş bölümü, çevrimdışı çalışma, canlı konum paylaşımı.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-12.1 | `lib/screens/field/field_team_panel.dart` |
| P-12.2 | `lib/screens/field/field_task_list.dart` |
| P-12.3 | `lib/screens/field/field_task_detail.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/field_team_panel_test.dart`

- AC-12.1 Saha görevlisi adıyla selamlanır, şu anki görevi öne çıkar
- AC-12.1 Son işlemler görevlerine bağlıdır ve yenisi en üste gelir
- AC-12.1 Bağlantı hatasında panel uyarı ve tekrar deneme gösterir
- AC-12.1 Geri gönderilen görevde yöneticinin notu öne çıkar
- AC-12.1 Görev durumu şeridi grupları doğru sayar ve listeyi açar
- AC-12.1 Görevlerim sekmesi gruplar, arar ve boş durumu gösterir
- AC-12.1 Son işlemlerden görev açılır, Tüm Görevler sekmeye gider
- AC-12.1 Hesabım sekmesi saha yetkilerini gösterir ve çıkış yapar
- AC-12.1 Son işlemler normal ekranda kendi alanında, kısada sayfayla kayar
- AC-12.1 Panel ve görev detayı küçük ekranda ve büyük yazıda taşmaz
- AC-12.2 Sıradaki görev başlatılır ve not ile yönetici onayına gider
- AC-12.2 Çalışma sonrası fotoğraf eklenip notla birlikte gönderilir
