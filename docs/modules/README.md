# Modül Belgeleri

Her belge bir modülün ne yaptığını, hangi veriyi kullandığını ve kurallarını anlatır. Modülü üreten promptlar [Promptlar](../prompts/README.md) klasöründedir.

## Modüller

| Modül | Gereksinimler | Prompt kümesi |
|---|---|---|
| [Kimlik Doğrulama](authentication.md) | FR-1.x | [06](../prompts/security/06-authentication.md) |
| [Ana Sayfa](dashboard.md) | FR-1.5, FR-4.4, FR-8.x | [08](../prompts/modules/08-citizen-home.md) |
| [Şehir Bilgisi](city-information.md) | FR-8.3 – FR-8.7 | [07](../prompts/modules/07-city-information.md) |
| [Arıza Bildirimi](infrastructure-report.md) | FR-2.x | [09](../prompts/modules/09-infrastructure-report.md) |
| [Harita ve Takip](map-and-tracking.md) | FR-2.7, FR-3.x | [10](../prompts/modules/10-map-and-tracking.md) |
| [Talep Yönetimi](ticket-management.md) | FR-4.x | [11](../prompts/modules/11-ticket-management.md) |
| [Saha Görevleri](field-tasks.md) | FR-5.x | [12](../prompts/modules/12-field-tasks.md) |
| [Bildirimler](notification.md) | FR-9.1, FR-9.2 | [13](../prompts/modules/13-notifications.md) |
| [Cenaze Hizmetleri](funeral-services.md) | FR-6.x | [14](../prompts/modules/14-funeral-services.md) |
| [Ulaşım ve Akıllı Durak](transportation.md) | FR-7.x | [15](../prompts/modules/15-transportation.md) |
| [Eczaneler](pharmacies.md) | FR-8.1, FR-8.2 | [16](../prompts/modules/16-pharmacies.md) |
| [Profil ve Ayarlar](profile-settings.md) | FR-9.3 – FR-9.6 | [17](../prompts/modules/17-profile-settings.md) |
| [Kullanıcı ve Birim Yönetimi](user-management.md) | FR-10.1, FR-10.2, FR-10.4 | [18](../prompts/modules/18-user-role-management.md) |
| [Rol ve Yetki Yönetimi](role-management.md) | FR-10.3 | [06](../prompts/security/06-authorization.md), [18](../prompts/modules/18-user-role-management.md) |
| [İzleme ve Raporlar](reporting.md) | FR-10.5 | [19](../prompts/modules/19-reporting.md) |

## Belge Yapısı

Modül belgeleri aynı yapıyı izler: amaç ve kapsam, veri modelleri, Firestore koleksiyonları, ekranlar, kullanıcı işlemleri ve iş kuralları, backend iletişimi, kimlik doğrulama ve yetki, hata yönetimi ve doğrulama, diğer modüllerle ilişki, test senaryoları, kodlama kuralları.

## Ortak Kurallar

Her modülde geçerlidir; modül belgeleri yalnızca kendine özgü olanları yazar.

| Konu | Kural |
|---|---|
| **Katmanlar** | Ekran → durum (provider) → depo ya da servis → model. Ekran Firestore'a doğrudan erişmez. |
| **Durum yönetimi** | `ChangeNotifier` ve `ListenableBuilder`; ek paket yoktur. |
| **Canlı veri** | Sorgular `LiveData` ile dinlenir, ekran kapanınca bırakılır. |
| **Yazma** | Birden çok belge tek Firestore işleminde yazılır. Başarısızsa hiçbir şey değişmez. |
| **Hata** | Kullanıcıya yalnızca `AppFailure` içindeki Türkçe açıklama gösterilir. |
| **Ekran durumları** | Yükleniyor, hata ve yeniden deneme, boş, dolu. |
| **Yetki** | Uygulamada `Permission`, sunucuda Security Rules. |
| **Erişilebilirlik** | 320 genişlikte ve büyük yazıda taşma olmaz; simge düğmelerin adı vardır. |
| **Test** | Her kabul kriterinin en az bir testi bulunur; test adı kriterin numarasıyla başlar. |

## Modüller Arası İlişki

```mermaid
flowchart LR
  KD["Kimlik Doğrulama"] --> AS["Ana Sayfa"]
  AS --> AB["Arıza Bildirimi"]
  AS --> SB["Şehir Bilgisi<br>ve Eczaneler"]
  AS --> UL["Ulaşım"]
  AS --> CH["Cenaze Hizmetleri"]
  AB --> TY["Talep Yönetimi"]
  TY --> SG["Saha Görevleri"]
  SG --> TY
  TY --> BL["Bildirimler"]
  TY --> HT["Harita ve Takip"]
  BL --> HT
  TY --> RP["İzleme ve Raporlar"]
  CH --> SB
  RY["Kullanıcı ve Rol<br>Yönetimi"] --> KD
  RY --> TY
```
