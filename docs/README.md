# ŞehirCep – Dokümantasyon

Bu klasör, ŞehirCep'in **Prompt Driven Development (PDD)** yaklaşımındaki gereksinim ve tasarım belgelerini içerir. Belgeler uygulamanın güncel hâlini anlatır; kod ile belgeler arasındaki tutarlılık buradan korunur.

## Belgeler

| Belge | İçerik |
|---|---|
| [01 – Proje Genel Bakış](01-project-overview.md) | Amaç, problem, çözüm, roller, modüller ve kapsam |
| [02 – Fonksiyonel Gereksinimler](02-functional-requirements.md) | Numaralı gereksinimler, iş kuralları ve doğrulamalar |
| [03 – Teknik Mimari](03-technical-architecture.md) | Katmanlar, klasör yapısı, veri akışı, hata yönetimi, testler |
| [04 – Veritabanı Tasarımı](04-database-design.md) | 23 koleksiyon, alanlar, ilişkiler ve veri bütünlüğü |
| [05 – Arayüz ve Deneyim](05-ui-ux-guidelines.md) | Ekran listesi, navigasyon, ekran durumları, tasarım dili |
| [06 – Kimlik ve Yetki](06-authentication-authorization.md) | Oturum, yetki matrisi, Security Rules |

## Okuma Sırası

1. **Projeyi tanımak için:** 01, ardından 02.
2. **Kodda çalışmak için:** 03, 04 ve 06.
3. **Ekran tasarlamak için:** 05.

## Çalışma Kuralları

1. Önce gereksinim yazılır, sonra kod üretilir.
2. Yapay zekâya verilen her prompt ilgili belgeye dayanır.
3. Üretilen kod incelenir ve test edilir.
4. Mimariyi, veriyi ya da yetkileri etkileyen her değişiklikte ilgili belge de güncellenir.

`images/` klasöründe belgelerde kullanılan ekran görüntüleri bulunur.
