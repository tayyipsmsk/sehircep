# ŞehirCep – Dokümantasyon

Bu klasör, ŞehirCep'in **Prompt Driven Development (PDD)** yaklaşımındaki gereksinim, tasarım, modül ve prompt belgelerini içerir. Belgeler uygulamanın güncel hâlini anlatır; kod ile belgeler arasındaki tutarlılık buradan korunur.

## Belgeler

| Belge | İçerik |
|---|---|
| [01 – Proje Genel Bakış](01-project-overview.md) | Amaç, problem, çözüm, roller, modüller ve kapsam |
| [02 – Fonksiyonel Gereksinimler](02-functional-requirements.md) | Numaralı gereksinimler, iş kuralları ve doğrulamalar |
| [03 – Teknik Mimari](03-technical-architecture.md) | Katmanlar, klasör yapısı, veri akışı, hata yönetimi, testler |
| [04 – Veritabanı Tasarımı](04-database-design.md) | 23 koleksiyon, alanlar, ilişkiler ve veri bütünlüğü |
| [05 – Arayüz ve Deneyim](05-ui-ux-guidelines.md) | Ekran listesi, navigasyon, ekran durumları, tasarım dili |
| [06 – Kimlik ve Yetki](06-authentication-authorization.md) | Oturum, yetki matrisi, Security Rules |
| [Modül Belgeleri](modules/README.md) | 15 modül: veri, ekranlar, iş kuralları, yetki, hata yönetimi, testler |
| [Promptlar](prompts/README.md) | 20 prompt kümesi, kabul kriterleri, gereksinim–prompt–kod–test tablosu |

## Okuma Sırası

1. **Projeyi tanımak için:** 01, ardından 02.
2. **Kodda çalışmak için:** 03, 04 ve 06.
3. **Ekran tasarlamak için:** 05.
4. **Bir özelliği değiştirmek için:** ilgili modül belgesi, ardından prompt kümesi.
5. **Projeyi yapay zekâyla yeniden üretmek için:** [Projeyi promptlardan üretme](prompts/README.md#projeyi-promptlardan-üretme).

## İzlenebilirlik

```mermaid
flowchart LR
  A["Gereksinim<br>FR-2.5"] --> B["Prompt<br>P-9.4"]
  B --> C["Kod<br>infrastructure_report.dart"]
  B --> D["Kabul kriteri<br>AC-9.4"]
  D --> E["Test<br>AC-9.4 Yakındaki bildirim…"]
```

| Kod | Anlamı | Yeri |
|---|---|---|
| FR-x.y | Fonksiyonel gereksinim | 02 |
| BR-x | İş kuralı | 02 |
| P-x.y | Prompt | `prompts/` ve kaynak dosyanın ilk satırı |
| AC-x.y | Kabul kriteri | `prompts/`, `modules/` ve test adları |

## Çalışma Kuralları

1. Önce gereksinim yazılır, sonra kod üretilir.
2. Yapay zekâya verilen her prompt ilgili belgeye dayanır.
3. Üretilen kod incelenir ve test edilir.
4. Mimariyi, veriyi ya da yetkileri etkileyen her değişiklikte ilgili belge de güncellenir.

`images/` klasöründe yalnızca uygulamanın logosu bulunur.
