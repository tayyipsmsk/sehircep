# ŞehirCep – PDD Dokümantasyonu

Bu klasör, ŞehirCep uygulamasının **Prompt Driven Development (PDD)** yaklaşımıyla geliştirilmesinde kullanılan tüm dokümanları içerir. Yapay zekâya verilen her prompt, buradaki gereksinim dokümanlarına dayanır. Kod ile dokümanlar arasındaki tutarlılık bu klasör üzerinden korunur.

## Doküman Yapısı

| Dosya | İçerik | Durum |
|---|---|---|
| [01-project-overview.md](01-project-overview.md) | Projenin amacı, kapsamı, roller ve modüller | Taslak |
| 02-functional-requirements.md | Fonksiyonel gereksinimler ve iş kuralları | Planlandı |
| 03-technical-architecture.md | Mimari, klasör yapısı, kodlama standartları | Planlandı |
| 04-database-design.md | Firestore koleksiyonları (en az 15), alanlar, ilişkiler | Planlandı |
| 05-ui-ux-guidelines.md | Ekran listesi (en az 15), navigasyon, tasarım kuralları | Planlandı |
| 06-authentication-authorization.md | Kimlik doğrulama, roller, yetki matrisi, Security Rules | Planlandı |
| `modules/` | Modül bazlı detaylı gereksinimler | Planlandı |
| `prompts/` | Yapay zekâya verilen prompt'lar ve sonuçları | Planlandı |

## PDD Çalışma Kuralları

1. Önce gereksinim dokümanı yazılır, sonra kod üretimine geçilir.
2. Her prompt, ilgili doküman(lar)a referans verir.
3. Yapay zekânın ürettiği kod incelenir ve test edilir.
4. Mimariyi etkileyen her değişiklikte ilgili doküman güncellenir.
5. Kullanılan prompt'lar ve sonuçları `prompts/` altında kayıt altına alınır.
