# 04 – Veritabanı ve Güvenlik Kuralları

**Amaç:** 23 koleksiyonun okuma ve yazma yardımcılarını, dizinlerini ve her isteği sunucuda denetleyen Security Rules dosyasını üretmek.

**Bağlam:** P-3.x modelleri, [04 – Veritabanı Tasarımı](../../04-database-design.md) (bütün alanlar) ve [06 – Kimlik ve Yetki](../../06-authentication-authorization.md) (yetki matrisi).

## Promptlar

### P-4.1 – Koleksiyonlar

```text
Cloud Firestore'da 23 kök koleksiyon kullan; alt koleksiyon yoktur, ilişkiler belge kimlikleriyle kurulur:

kimlik       users, profile_photos, departments, roles
bildirim     report_categories, reports, report_photos, report_supports, ticket_activities, notifications
cenaze       death_notices, cemeteries, graves
ulaşım       transit_stops, transit_lines, transit_cards, card_transactions
şehir        news, city_stories, pharmacies, duty_pharmacies, city_places, help_articles

Alan adları ve türleri docs/04-database-design.md belgesindekilerle birebir aynı olsun. Anlamlı belge kimlikleri:
- users ve profile_photos: Authentication kullanıcı kimliği (uid); roles: rolün adı (systemAdmin …)
- report_photos: {reportId}_before / {reportId}_after
- report_supports: {reportId}_{userId}_{kind}   → aynı kişi aynı tepkiyi ikinci kez veremez
- notifications: ilgili ticket_activities belgesinin kimliği
- transit_cards: {userId}_{number}
- graves: duyurudan kaydedilen mezarda duyurunun kimliği

Enum değerleri adlarıyla (ör. "awaitingApproval"), para kuruş, saat günün dakikası, konum GeoPoint, zaman
sunucu saati (FieldValue.serverTimestamp) olarak yazılır. Fotoğraf Storage yerine bytes alanındadır.
```

### P-4.2 – Firestore yardımcıları

```text
// lib/repositories/firestore_values.dart
// Sunucu saati henüz yazılmamış belgede `null` olabilir.
DateTime? dateOf(Object? value) => value is Timestamp ? value.toDate() : null;
// `GeoPoint` alanının haritadaki karşılığı.
LatLng pointOf(Object? value) => value is GeoPoint ? LatLng(value.latitude, value.longitude) : const LatLng(0,
    0);
GeoPoint geoPointOf(LatLng point) => GeoPoint(point.latitude, point.longitude);

// lib/repositories/firestore_failures.dart
// İnternet yokken gösterilen açıklama.
const offlineMessage = 'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.';
// Firestore hatasını kullanıcıya gösterilecek Türkçe açıklamaya çevirir.
AppFailure firestoreFailure(Object error, {required String fallback});
// Firestore işlemini çalıştırır; hata olursa [AppFailure] fırlatır.
Future<T> guardFirestore<T>(Future<T> Function() action, { required String fallback});
// Canlı sorgunun hatalarını [AppFailure] olarak iletir.
Stream<T> guardStream<T>(Stream<T> stream);
// Okuma hatalarının ortak açıklaması.
const loadFailed = 'Bilgiler yüklenemedi. Lütfen tekrar deneyin.';
// Birbirine bağlı kayıtları tek işlemde yazar. [action] kullanıcıya gösterilecek bir engel dönerse hiçbir şey
// yazılmaz ve açıklama [AppFailure] olarak fırlatılır. İşlem internet olmadan kaydedilmiş gibi görünmez;
// bağlantı yoksa hata verir.
Future<void> runWrite(Future<String?> Function(Transaction transaction) action);
- firestoreFailure: AppFailure aynen; TimeoutException, unavailable, deadline-exceeded → offlineMessage;
  permission-denied → "Bu işlem için yetkiniz yok."; resource-exhausted → "Günlük kullanım sınırına ulaşıldı.
  Lütfen daha sonra tekrar deneyin."; diğerleri fallback.
- runWrite: runTransaction (20 sn), tamamı en çok 30 sn; hata açıklaması "İşlem kaydedilemedi. Lütfen tekrar
  deneyin." İşlev bir açıklama (metin) döndürürse yazma yapılmaz ve bu metin AppFailure olarak fırlatılır; null
  başarı demektir. Bu yüzden denetimler tx.set/update çağrılarından önce yapılır.

Birden çok belgeyi ilgilendiren her yazma runWrite ile tek işlemde yapılır: bildirim + fotoğraf + işlem kaydı;
durum değişikliği + işlem kaydı + vatandaşa bildirim; destek + sayaç; kart + hareket; duyuru + mezar kaydı.
Belgeler okunurken eksik ya da yanlış türdeki alan uygulamayı çökertmez, varsayılan değer kullanılır.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/repositories/firestore_values.dart
- DateTime? dateOf(Object? value) → Sunucu saati henüz yazılmamış belgede `null` olabilir.
- LatLng pointOf(Object? value) → `GeoPoint` alanının haritadaki karşılığı.
lib/repositories/firestore_failures.dart
- Future<T> guardFirestore<T>(Future<T> Function() action, { required String fallback}) → Firestore işlemini
  çalıştırır; hata olursa AppFailure fırlatır.
- Stream<T> guardStream<T>(Stream<T> stream) → Canlı sorgunun hatalarını AppFailure olarak iletir.
```

### P-4.3 – Security Rules: yardımcılar, kullanıcı, birim, rol

```text
firestore.rules dosyasını yaz (rules_version '2'). Kuralı yazılmayan koleksiyon kapalıdır.

Yardımcı işlevler:
- signedIn(), isSelf(uid), me() → oturumdaki kişinin users belgesi
- isActiveAdmin() → users belgesi var, role 'systemAdmin' ve active true
- can(permission) → oturum açık, me().active ve yetki roles/{me().role}.permissions listesinde
- staffSees(departmentId) → can('viewAllTickets') ya da kişinin birimi aynı ve
  (can('viewDepartmentTickets') ya da can('viewTeamTasks'))
- validText(value, min, max); hasExactly(data, fields) → yalnızca ve tamamı bu alanlar
- "Belgedeki alanlar" 04 – Veritabanı Tasarımı'ndaki tablodur: users dışındaki bütün yeni belgelerde alanların tamamı
  bulunur, boş olan null ya da '' yazılır; atlanan alan reddedilir.

users/{uid}
- read: kendisi ya da aktif Sistem Yöneticisi. delete: kimse.
- Zorunlu alan listesi yoktur, yalnızca izin verilen alanlar denetlenir. phone ve district için sınır yoktur.
- create (kendisi): role 'citizen', active true, departmentId null, email oturumdaki e-posta, createdAt sunucu
  saati, ad 2–80 karakter. create (yönetici): geçerli rol, birim gerektiren rolde var olan birim, diğerlerinde null;
  ad 2–80 karakter, createdAt ve updatedAt sunucu saati.
- update (kendisi): yalnızca name, phone, district, notificationPrefs, seenStories, updatedAt; ad yine
  2–80 karakter, seenStories harita (map) ve en çok 100 kayıt, updatedAt sunucu saati.
- update (yönetici): e-posta ve createdAt değişmez; yönetici kendi role ve active alanını değiştiremez.
- İzin verilen alanlar: name, email, role, departmentId, active, phone, district, notificationPrefs, seenStories,
  createdAt, updatedAt.

profile_photos/{uid}: get, delete kendisi; list kapalı; create/update kendisi ve hesabı aktifse; tam olarak
contentType ('image/jpeg'), data (bytes, en çok 200 * 1024), updatedAt.

departments: read oturum açmış herkes; create ve delete aktif yönetici (name 2–80 karakter, order int, createdAt sunucu saati);
update yok.
roles: read oturum açmış herkes; belge kimliği beş rol adından biri; create/update aktif yönetici, 'systemAdmin' rolü hariç, permissions yalnızca
bilinen 13 yetki adından; delete yok. Yazılan alanlar permissions ve updatedAt'tir (sunucu saati).
```

### P-4.4 – Security Rules: bildirim ve talep

```text
report_categories: read oturum açmış herkes, write yok.

reports/{reportId}
- read herkes (harita misafire de açık), delete yok.
- create: can('createRequests'); tam olarak belgedeki alanlar; ownerId kendisi; category, title
  ("{kategori adı} bildirimi") ve departmentId kategori belgesiyle aynı; address 3–200, note 0–1000 karakter;
  status 'received', sayaçlar 0, hasPhoto true, hasAfterPhoto false, resolutionNote '', completedAt null;
  previousReportTitle null ya da 1–120 karakter; aynı işlemde {reportId}_before fotoğrafı ve 'received' işlem
  kaydı yazılmış olmalı.
- update, lastActivityId değişiyorsa durum adımıdır. Aynı işlemde oluşturulan ticket_activities kaydı ile
  doğrulanır: kayıt yeni, ticketId, type, departmentId ve actorId uyuşuyor. updatedAt sunucu saati ve yalnızca o
  adımın alanları değişebilir. Personel adımlarında staffSees(mevcut departmentId) de gerekir:
  Kayıttaki departmentId, adımdan sonraki birimdir (atamada yeni birim).
  | adım | önceki durum | yeni durum | yetki | ek alanlar |
  | assigned | received, assigned, inProgress, awaitingApproval | assigned | assignTickets | departmentId (var olan birim) |
  | started | assigned | inProgress | workOnTasks | – |
  | submitted | inProgress | awaitingApproval | workOnTasks | hasAfterPhoto (true ise _after fotoğrafı da yazılır) |
  | approved | awaitingApproval | completed | reviewTickets | completedAt, resolutionNote (0–1000) |
  | returned | awaitingApproval | assigned | reviewTickets | – |
  | cancelled | received | cancelled | createRequests ve kaydın sahibi | – |
- update, lastActivityId değişmiyorsa tepkidir: can('supportReports'); yalnızca supportCount ya da likeCount, kişinin
  destek belgesi aynı işlemde oluşuyorsa +1, siliniyorsa −1.

report_photos: get herkes, list ve delete yok. create: 'before' yalnızca aynı işlemde oluşan kendi bildirimi için;
'after' yalnızca bildirim aynı işlemde inProgress → awaitingApproval olurken (update de yalnızca bu durumda).
image/jpeg, en çok 700 * 1024 bayt, kimlik {reportId}_{kind}, uploadedBy kendisi.

report_supports: get, belge kimliği '_{kendi uid}_(support|like)' ile bitiyorsa (belge henüz yokken de okunabilir); list yalnızca
kendi kayıtları. create: can('supportReports'), kimlik kurala uygun; like
yalnızca completed bildirimde, support tamamlanmamış, iptal edilmemiş ve başkasına ait bildirimde; ilgili sayaç
aynı işlemde 1 artar. delete: kendi kaydı, sayaç 1 azalır. update yok.

ticket_activities: read staffSees(departmentId); create yalnızca ilgili bildirimin lastActivityId alanı aynı işlemde
bu kayda geçiyorsa; note 0–1000, submitted ve returned için en az 1 karakter; update ve delete yok.

notifications: read alıcısı. create: kimliği aynı işlemdeki işlem kaydınınki; işlemi yapan kendisi; tür assigned,
started ya da approved; userId bildirimin sahibi; kind requestStatus ya da fieldTeam; title 1–80, body 1–500; read
false. update: alıcısı, yalnızca read → true. delete yok.
```

### P-4.5 – Security Rules: cenaze, kart ve şehir içeriği

```text
death_notices/{noticeId}
- get herkes; list herkes ama sorgu sınırı en çok 100 (watchOwned dahil her liste sorgusu limit(100) yazar).
- create: can('createRequests'), ownerId kendisi, ad 2–80, taziye adresi 0–200, graveLocation null; program ya
  tamamen boş ya da geçerli.
  Geçerli program: ceremonyAt, bildirimin 1 gün öncesinden sonra ve şimdiden en çok 32 gün ileride; prayer Sabah,
  Öğle, Cuma, İkindi, Akşam, Yatsı; mosque 2–120; cemetery ve cemeteryLocation mezarlık belgesiyle aynı;
  listedAt = ceremonyAt. Boş program: ceremonyAt, cemeteryId, cemeteryLocation null; metinler ''; listedAt = createdAt.
- update: yalnızca sahibi ve can('createRequests'). Program değişikliği mezar yeri kaydedilmemişken yapılır. Mezar
  yeri: programı var, ceremonyAt'ten en erken 1 gün önce, mezarlık merkezine en çok 3100 m ve graves belgesi aynı
  işlemde aynı konumla yazılır. Kaydedilmiş program boşaltılamaz, yalnızca geçerli başka bir programla değişir. Ad, sahip ve oluşturma tarihi değişmez.
- delete: sahibi ya da aktif Sistem Yöneticisi; mezar kaydı varsa aynı işlemde silinir.

graves: get herkes; list sorgu sınırı en çok 50; create/update yalnızca aynı kimlikli duyurunun sahibi ve duyuruyla
aynı bilgilerle (tam olarak name, cemeteryId, cemetery, location, burialDate = ceremonyAt, searchKeys), searchKeys 1–150 öğe; delete yalnızca aynı kimlikli duyuru
işlemden önce var ve aynı işlemde siliniyorsa (duyurusu olmayan hazır kayıtlar silinemez); aktif Sistem Yöneticisi ya da
createRequests yetkili duyuru sahibi. cemeteries: read herkes, write yok.

transit_cards/{uid}_{number}: list sahibi; get belge kimliği kendi uid'siyle başlayana (belge henüz yokken de okunur;
kart eklenirken var mı diye bakılır); create ve update için me().active; create kendi kartı, lastTransactionId null, numara 10 rakam, bakiye 0, active true;
update ya yalnızca active ya da yükleme: kart aktif, yeni topUp hareketi aynı işlemde, bakiye tam o tutar kadar artar
ve 500000'i aşmaz. delete yok.
card_transactions: get ve list sahibi (sınır en çok 50); create yalnızca 'topUp', 1000–100000 kuruş, line '';
kartın lastTransactionId alanı aynı işlemde bu kayda geçer. update ve delete yok.

transit_stops, transit_lines, news, city_stories, pharmacies, duty_pharmacies, city_places, help_articles:
read herkes (misafir dahil), write kimse; içerik Firebase konsolundan yönetilir.
```

### P-4.6 – Dizinler

```text
firestore.indexes.json:
- ticket_activities: departmentId artan, createdAt azalan
- graves: cemeteryId artan, searchKeys dizi içerir
- card_transactions: ownerId artan, cardId artan, createdAt azalan
- report_photos.data ve profile_photos.data alanlarının dizinini kapat (fieldOverrides, boş liste).
```

### P-4.7 – Kural testleri

```text
tool/firebase/firestore_rules.test.mjs dosyasında @firebase/rules-unit-testing ve node:test ile her koleksiyonun
izin verilen ve reddedilen isteklerini öykünücüde dene. En az şu senaryolar bulunsun:

users koleksiyonu:
- AC-4.1 kayıt olan kişi kendi belgesini Vatandaş rolüyle açar
- AC-4.1 kayıtta kendine yönetici rolü veremez
- AC-4.1 başkası adına ya da farklı e-postayla belge açamaz
- AC-4.9 herkes yalnızca kendi belgesini okur
- AC-4.11 aktif Sistem Yöneticisi tüm belgeleri okur, pasif yönetici okuyamaz
- AC-4.1 kişi adını ve telefonunu değiştirir, rolünü ve aktifliğini değiştiremez
- AC-4.9 kişi yalnızca kendi gördüğü durumları kaydeder
- AC-4.11 Sistem Yöneticisi rol ve aktiflik değiştirir; kimse belge silemez
- AC-4.11 yönetici personeli var olan bir birime bağlar
- AC-4.1 yönetici giriş adresini, kendi rolünü ve aktifliğini değiştiremez
- AC-4.11 yeni personelin belgesini yalnızca aktif yönetici yazar
- AC-4.9 birim yöneticisi başka kullanıcıyı okuyamaz ve değiştiremez
- AC-4.7 kuralı yazılmamış koleksiyonlar kapalıdır
departments koleksiyonu:
- AC-4.11 oturum açmış herkes birimleri okur, misafir okuyamaz
- AC-4.11 birimi yalnızca aktif yönetici ekler ve siler, kimse adını değiştiremez
roles koleksiyonu:
- AC-4.11 oturum açmış herkes rolleri okur
- AC-4.11 yönetici yetkileri değiştirir; Sistem Yöneticisi rolü kilitlidir
- AC-4.11 yönetici olmayan rol yetkilerini değiştiremez
profile_photos koleksiyonu:
- AC-4.9 herkes kendi fotoğrafını ekler, görür, değiştirir ve kaldırır
- AC-4.9 başkasının fotoğrafı görülemez, değiştirilemez ve kaldırılamaz
- AC-4.9 büyük, başka türde ya da fazladan alanlı fotoğraf ve pasif hesap kabul edilmez
reports koleksiyonu:
- AC-4.2 misafir haritadaki bildirimleri ve fotoğrafı görür, bildirim gönderemez
- AC-9.6 vatandaş bildirimini fotoğrafı ve işlem kaydıyla gönderir
- AC-9.6 eksik ya da değiştirilmiş bildirim kabul edilmez
- AC-4.2 personel ve pasif hesap bildirim gönderemez
- AC-4.2 birim yöneticisi kendi biriminin talebini atar, başka birimin talebine dokunamaz
- AC-4.2 atama başka bir birime yapılabilir ama var olan bir birim olmalıdır
- AC-4.2 saha ekibi yalnızca kendi biriminin görevini başlatır ve onaya gönderir
- AC-4.2 geri gönderilen işin çalışma fotoğrafı yenilenebilir
- AC-4.2 işi yönetici onaylar ya da notla geri gönderir; saha ekibi onaylayamaz
- AC-4.2 yönetici eksik işi notuyla ekibe geri gönderir
- AC-4.2 adım atlanamaz, tamamlanan talep yeniden açılamaz
- AC-4.3 işlem kaydı olmadan ya da yanlış kayıtla durum değişmez
- AC-4.2 gözlemci ve vatandaş durum değiştiremez, kimse bildirimi silemez
- AC-4.5 vatandaş kendi bildirimini ekip atanmadan önce iptal eder
- AC-4.5 ekip atanan ya da çözülen bildirim iptal edilemez
- AC-4.5 iptal edilen bildirim atanamaz ve yeniden açılamaz
- AC-4.2 Sistem Yöneticisi her birimin talebini atayabilir
- AC-9.6 bildirim fotoğrafı sonradan değiştirilemez, bildirimsiz fotoğraf yazılamaz
report_supports koleksiyonu:
- AC-4.4 vatandaş başkasının açık bildirimini bir kez destekler ve geri alır
- AC-4.4 sayaç şişirilemez, belge olmadan değişmez
- AC-4.4 kişi kendi açık bildirimini destekleyemez, çözülen bildirimini beğenebilir
- AC-4.4 personel destek veremez, kimse başkasının tepkisini göremez
ticket_activities koleksiyonu:
- AC-4.2 personel yalnızca görebildiği birimin geçmişini okur
- AC-4.3 geçmişe tek başına kayıt eklenemez, kayıt değiştirilemez ve silinemez
notifications koleksiyonu:
- AC-4.9 bildirim yalnızca işlemi yapan personelce, bildirimin sahibine yazılır
- AC-4.9 vatandaş yalnızca kendi bildirimini okur ve okundu işaretler
report_categories koleksiyonu:
- AC-4.7 oturum açan okur, uygulamadan kimse değiştiremez
death_notices koleksiyonu:
- AC-4.10 vatandaşın bildirimi onay beklemeden herkese açık duyuru olur
- AC-4.10 program belli değilken de vefat bildirilir
- AC-4.10 vatandaş kendi bildirimlerini listeler
- AC-4.10 misafir, personel, pasif hesap ve başkası adına bildirim kabul edilmez
- AC-4.10 duyuruya kişisel bilgi ya da hazır mezar yeri eklenemez
- AC-4.10 program eksik ya da uydurma olamaz
- AC-4.10 programı sonradan yalnızca bildiren vatandaş ekler ve değiştirir
- AC-4.10 geçen günün programı eklenebilir, bildirimden önceki gün eklenemez
- AC-4.10 adı, sahibi ve bildirim tarihi değiştirilemez
- AC-4.10 duyuruyu bildiren vatandaş ve Sistem Yöneticisi kaldırır
mezar yerinin kaydedilmesi:
- AC-4.6 bildiren vatandaş mezarı haritada işaretler, kayıt herkesçe aranır
- AC-4.6 yanlış işaretlenen yer düzeltilir
- AC-4.6 programsız ya da cenaze günü gelmeden kaydedilemez
- AC-4.6 mezarlığın dışındaki bir yer kabul edilmez
- AC-4.6 duyuru ile mezar kaydı birlikte ve aynı bilgilerle yazılır
- AC-4.6 mezar yeri kaydedilince program değişmez, duyuru mezar kaydıyla kaldırılır
- AC-4.6 Sistem Yöneticisi duyuruyu mezar kaydıyla birlikte kaldırır, birini tek başına kaldıramaz
cemeteries ve graves koleksiyonları:
- AC-4.7 misafir mezarlıkları okur ve mezar arar, tüm kayıtları indiremez
- AC-4.7 mezarlıklar ve hazır mezar kayıtları uygulamadan değiştirilemez
transit_stops ve transit_lines koleksiyonları:
- AC-4.7 misafir durakları ve hatları okur, uygulamadan kimse değiştiremez
transit_cards koleksiyonu:
- AC-4.9 vatandaş kartını ekler, yalnızca kendisi görür
- AC-4.9 hazır bakiyeli, hatalı numaralı ya da başkası adına kart eklenemez
- AC-4.9 kart kaldırılır ve yeniden eklenir, belgesi silinmez
card_transactions koleksiyonu:
- AC-4.4 bakiye yalnızca yükleme kaydıyla ve kayıttaki tutar kadar artar
- AC-4.4 tutar sınırları ve en yüksek bakiye korunur
- AC-4.4 biniş kaydı uydurulamaz, başkasının ya da kaldırılmış karta yüklenemez
- AC-4.9 hareketleri yalnızca kart sahibi okur, kimse değiştiremez
news, city_stories, pharmacies, duty_pharmacies, city_places ve help_articles koleksiyonları:
- AC-4.7 misafir dahil herkes okur, yönetici dahil kimse uygulamadan yazamaz

Çalıştırma: firebase emulators:exec --only firestore "npm --prefix tool/firebase run test:rules"
```

## Kabul Kriterleri

Bu kümenin kriterleri `firestore_rules.test.mjs` testleriyle doğrulanır.

- **AC-4.1** Kayıt olan kişi yalnızca Vatandaş rolüyle belge açar; kimse kendi rolünü yükseltemez.
- **AC-4.2** Personel yalnızca görebildiği birimin talebinde, yetkisi olan adımı uygular; adım atlanamaz.
- **AC-4.3** Durum, işlem kaydı olmadan değişmez; işlem geçmişi değiştirilemez ve silinemez.
- **AC-4.4** Destek sayacı ve kart bakiyesi yalnızca kendi kaydıyla aynı işlemde değişir.
- **AC-4.5** Vatandaş bildirimini ekip atanmadan önce iptal eder, sonra edemez.
- **AC-4.6** Mezar yeri cenaze gününden önce ve mezarlık dışına kaydedilemez.
- **AC-4.7** Şehir içeriğini herkes okur, uygulamadan kimse yazamaz; kuralı yazılmamış koleksiyon kapalıdır.
- **AC-4.8** Telefondaki boş önbellek, sunucu cevap verene kadar "içerik yok" sayılmaz.
- **AC-4.9** Kullanıcı bilgisi, profil fotoğrafı, bildirim ve kart kayıtlarını yalnızca sahibi okur; kullanıcı bilgisini Sistem Yöneticisi de görür.
- **AC-4.10** Vefat duyurusu eksik ya da uydurma bilgiyle yazılamaz; yalnızca bildiren değiştirir, bildiren ya da Sistem Yöneticisi kaldırır.
- **AC-4.11** Kullanıcı, rol ve birim kayıtlarını yalnızca aktif Sistem Yöneticisi değiştirir.

## Kapsam Dışı

Cloud Functions, Storage ve yönetici işlemleri için ayrı sunucu.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-4.2 | `lib/repositories/firestore_values.dart`, `lib/repositories/firestore_failures.dart` |
| P-4.3 | `firestore.rules` |
| P-4.4 | `firestore.rules` |
| P-4.5 | `firestore.rules` |
| P-4.6 | `firestore.indexes.json` |
| P-4.7 | `tool/firebase/firestore_rules.test.mjs` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/city_status_test.dart`

- AC-4.8 Telefondaki boş kayıt sunucu cevap verene kadar sayılmaz
