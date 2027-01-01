# Prompt Driven Development – ŞehirCep

Bu klasör, projenin **tek doğruluk kaynağıdır**. Uygulamadaki her özellik burada numaralandırılmış bir prompt kümesiyle tanımlanır. Kod değişecekse önce ilgili prompt güncellenir, ardından kod o prompttan yeniden üretilir ya da düzenlenir.

Promptlar, geliştirme boyunca verilen isteklerin ve alınan kararların konu konu toplanmış, uygulamanın güncel hâline göre düzenlenmiş biçimidir.

## Yöntem

1. **Özelliği tanımla:** Amaç, bağlam ve kapsam dışı maddeler yazılır.
2. **Prompt kümesini yaz:** Her küme, sırayla çalıştırılacak net promptlardan oluşur. Her prompt tek bir sorumluluğa odaklanır: model, kural, depo ya da ekran.
3. **Kabul kriterlerini yaz:** Ölçülebilir ve test edilebilir maddeler.
4. **Üret:** Promptlar yapay zekâ asistanına sırasıyla verilir.
5. **Doğrula:** `flutter analyze` ve testler çalıştırılır, kabul kriterleri tek tek denetlenir.
6. **İzle:** Gereksinim ↔ prompt ↔ dosya ↔ test eşlemesi aşağıdaki tabloda tutulur.

## Prompt şablonu

| Başlık | İçerik |
|---|---|
| **Amaç** | Kümenin tek cümlelik hedefi |
| **Bağlam** | Dayandığı promptlar ve gereksinimler (FR, BR) |
| **Promptlar** | Asistana verilecek, kopyalanmaya hazır metinler (P-x.y) |
| **Kabul Kriterleri** | Doğrulanabilir maddeler (AC-x.y) |
| **Kapsam Dışı** | Bilinçli olarak yapılmayanlar |
| **Çıktılar** | Üretilen dosyalar ve test senaryoları |

Promptlarda Dart kodu bulunmaz. Sınıflar, alanlar, işlevler ve ekranlar düz yazıyla tarif edilir; kodun tamamını asistan yazar. Tür ve parametrelerin nasıl yazıldığı [Genel Kurallar](rules/general-rules.md) dosyasındadır.

## Klasör yapısı

```
prompts/
├── README.md    Yöntem, sıra ve izlenebilirlik
├── setup/       Kurulum, tasarım sistemi, veri modelleri, başlangıç verisi
├── security/    Kimlik doğrulama ve yetkilendirme
├── modules/     Uygulamanın özellikleri
├── screens/     Ekranların yerleşimi ve ölçüleri
└── rules/       Genel kurallar, Firestore güvenlik kuralları, test ve kalite
```

Dosya adındaki numara çalıştırma sırasıdır ve prompt kodlarıyla aynıdır: `modules/09-infrastructure-report.md` dosyasındaki promptlar P-9.x, kabul kriterleri AC-9.x kodunu taşır. `screens/` klasöründeki dosya, aynı adlı kümenin ekranlarını anlatır.

Bütün promptlara eklenen sistem bağlamı [Genel Kurallar](rules/general-rules.md) dosyasındadır.

## Projeyi promptlardan üretme

1. Flutter 3.47 kurulu bir bilgisayarda boş bir klasör açın. Asistana `docs/` klasörünün tamamını verin.
2. [Genel Kurallar](rules/general-rules.md) metnini sistem bağlamı olarak ekleyin.
3. Kümeleri klasöre göre değil, 01'den 20'ye numara sırasıyla çalıştırın. 06 numaralı küme iki dosyadır; promptları P-6.1'den P-6.8'e sırayla verilir. Bir kümedeki bütün promptlar bitince o kümenin test senaryolarını yazdırın, `flutter analyze` ve testleri çalıştırın, ardından sonraki kümeye geçin.
4. P-1.3'te kendi Firebase projenizi bağlayın. P-4.x kurallarını yükleyin, P-5.x betiğini çalıştırın, P-5.6 ile ilk yöneticiyi açın.
5. Bu belgelerde logo dışında görsel yoktur. Görsel gelecek yerler P-2.7'de yazar; dosya konmayan yerde boş görsel kutusu görünür. Uygulama simgeleri P-2.8'dedir.
6. Ekran içeren kümelerde önce [screens/](screens) klasöründeki **Yerleşim ve Ölçüler** dosyasını asistana verin; bütün boşluk, yazı, renk ve boyut değerleri oradadır.
7. Üretilen her ekranı `screens/` klasöründeki dosyanın yerleşim ve ölçüleriyle satır satır karşılaştırın; yerleşim, renk, yazı ve aralık farkı kalmayana kadar düzelttirin.

| Prompt metninde birebir verilen | Asistanın yazdığı |
|---|---|
| Dosya, sınıf, alan ve işlev adları; Firestore alanları | İşlevlerin gövdeleri |
| Ekran metinleri, renkler, simgeler, ölçüler | Bileşen ağacının ayrıntıları |
| İş kuralları, sınırlar, hata açıklamaları | Yardımcı özel sınıflar |
| Güvenlik kuralı koşulları ve test senaryoları | Testlerin adım sırası |

## Sıra ve izlenebilirlik

| # | Klasör | Prompt kümesi | Gereksinimler | Üretilen dosyalar | Testler |
|---|---|---|---|---|---|
| 01 | setup | [Proje Kurulumu](setup/01-project-setup.md) | — | `pubspec.yaml`, `analysis_options.yaml`, `firebase_options.dart`, `firebase_emulator.dart`, `firebase.json`, `firestore.indexes.json`, `main.dart`, `app.dart`, `app_failure.dart`, `date_texts.dart`, `distance_text.dart`, `money_text.dart`, `search_text.dart`, `directions_service.dart`, `phone_service.dart`, `share_service.dart`, `location_service.dart`, `web_data.dart` | `device_services_test.dart`, `home_and_notifications_test.dart`, `locale_test.dart`, `transport_screen_test.dart` |
| 02 | setup | [Tasarım Sistemi](setup/02-design-system.md) | — | `app_brand.dart`, `role_style.dart`, `smart_city_logo.dart`, `app_surfaces.dart`, `empty_state_view.dart`, `state_views.dart`, `live_data.dart`, `now_builder.dart`, `city_map.dart`, `phone_call.dart`, `empty_image_box.dart`, `assets/images/`, `sehircep_logo.svg`, `android/app/src/main/res/`, `ios/Runner/Assets.xcassets/`, `macos/Runner/Assets.xcassets/`, `web/icons/` | `empty_image_box_test.dart`, `startup_screen_test.dart`, `user_avatar_test.dart` |
| 03 | setup | [Veri Modelleri](setup/03-domain-models.md) | BR-2, BR-6, BR-7, BR-8 | `user_role.dart`, `app_user.dart`, `department.dart`, `profile_details.dart`, `operation_ticket.dart`, `ticket_activity.dart`, `report.dart`, `report_transition.dart`, `app_notification.dart`, `cemetery.dart`, `funeral_plan.dart`, `death_notice.dart`, `transit.dart`, `transit_card.dart`, `city_content.dart`, `city_place.dart`, `city_weather.dart`, `market_rates.dart` | `organization_test.dart`, `pharmacies_screen_test.dart`, `transport_card_test.dart`, `transport_screen_test.dart` |
| 04 | rules | [Veritabanı ve Güvenlik Kuralları](rules/04-database-and-security.md) | BR-2 – BR-6, BR-8, BR-12 | `firestore_values.dart`, `firestore_failures.dart`, `firestore.rules`, `firestore.indexes.json`, `firestore_rules.test.mjs` | `firestore_rules.test.mjs`, `city_status_test.dart` |
| 05 | setup | [Başlangıç Verisi](setup/05-initial-data.md) | FR-7.1, FR-8.1 – FR-8.6 | `package.json`, `base_data.mjs`, `city_data.mjs`, `content_data.mjs`, `place_data.mjs` | `city_status_test.dart`, `organization_test.dart` |
| 06 | security | [Kimlik Doğrulama](security/06-authentication.md) | FR-1.1 – FR-1.7 | `auth_service.dart`, `user_repository.dart`, `session_store.dart`, `navigation.dart`, `startup_screen.dart`, `login_screen.dart`, `citizen_registration_screen.dart`, `legal_text_sheet.dart`, `turkish_phone_formatter.dart` | `auth_flow_test.dart`, `guest_mode_test.dart`, `organization_test.dart`, `role_entry_test.dart`, `sign_out_test.dart`, `startup_screen_test.dart`, `widget_test.dart` |
| 06 | security | [Yetkilendirme](security/06-authorization.md) | FR-1.6, FR-10.3 | `organization_repository.dart`, `organization_store.dart`, `access_control.dart`, `access_rules.dart`, `auth_gate.dart` | `access_control_test.dart`, `closed_permissions_test.dart`, `organization_test.dart` |
| 07 | modules | [Şehir Bilgisi ve Durumlar](modules/07-city-information.md) | FR-8.3 – FR-8.7, BR-9 | `city_content_repository.dart`, `city_status.dart`, `city_story_store.dart`, `city_stories.dart`, `content_widgets.dart`, `news_screen.dart`, `news_detail_screen.dart`, `city_guide_screen.dart`, `city_places_screen.dart`, `place_detail_screen.dart`, `place_widgets.dart`, `nearby_place_list.dart`, `city_info_screen.dart` | `city_news_test.dart`, `city_places_test.dart`, `city_status_test.dart`, `city_stories_test.dart`, `nearby_places_test.dart`, `pharmacies_screen_test.dart` |
| 08 | modules | [Vatandaş Ana Sayfası](modules/08-citizen-home.md) | FR-8.3, FR-8.8 | `weather_service.dart`, `market_service.dart`, `home_live_cards.dart`, `citizen_home.dart` | `city_news_test.dart`, `city_places_test.dart`, `city_stories_test.dart`, `home_and_notifications_test.dart`, `home_layout_test.dart`, `home_live_cards_test.dart` |
| 09 | modules | [Arıza Bildirimi](modules/09-infrastructure-report.md) | FR-2.1 – FR-2.6, BR-1, BR-3 | `photo_service.dart`, `photo_source_sheet.dart`, `report_repository.dart`, `report_photo_repository.dart`, `location_picker_screen.dart`, `infrastructure_report.dart`, `report_category_icon.dart` | `citizen_requests_test.dart`, `device_services_test.dart`, `widget_test.dart` |
| 10 | modules | [Harita ve Talep Takibi](modules/10-map-and-tracking.md) | FR-2.7, FR-3.1 – FR-3.6, BR-2, BR-5, BR-12 | `citizen_feed_store.dart`, `citizen_map.dart`, `report_status_chip.dart`, `map_report_detail.dart`, `report_photo_view.dart`, `my_requests_screen.dart` | `citizen_requests_test.dart`, `sign_out_test.dart`, `widget_test.dart` |
| 11 | modules | [Talep Yönetimi](modules/11-ticket-management.md) | FR-4.1 – FR-4.5, BR-3, BR-4 | `operations_store.dart`, `staff_shell.dart`, `operation_widgets.dart`, `unit_manager_panel.dart`, `manager_records_page.dart`, `manager_ticket_detail.dart` | `operations_activity_test.dart`, `operations_store_test.dart`, `ticket_records_test.dart`, `unit_manager_panel_test.dart` |
| 12 | modules | [Saha Görevleri](modules/12-field-tasks.md) | FR-5.1 – FR-5.4 | `field_team_panel.dart`, `field_task_list.dart`, `field_task_detail.dart` | `field_team_panel_test.dart` |
| 13 | modules | [Bildirimler](modules/13-notifications.md) | FR-9.1, FR-9.2 | `notification_repository.dart`, `citizen_feed_store.dart`, `notifications_screen.dart` | `home_and_notifications_test.dart` |
| 14 | modules | [Cenaze Hizmetleri](modules/14-funeral-services.md) | FR-6.1 – FR-6.7, BR-6 | `cemetery_repository.dart`, `death_notice_repository.dart`, `funeral_services.dart`, `funeral_widgets.dart`, `death_notice_form.dart`, `funeral_plan_fields.dart`, `death_notice_plan.dart`, `death_notices_screen.dart`, `death_notice_detail.dart`, `notice_card.dart`, `own_notices.dart`, `grave_search_screen.dart` | `death_notice_test.dart`, `funeral_services_test.dart` |
| 15 | modules | [Ulaşım & Akıllı Durak](modules/15-transportation.md) | FR-7.1 – FR-7.5, BR-7, BR-8 | `transit_repository.dart`, `transit_card_repository.dart`, `transport_screen.dart`, `transport_widgets.dart`, `transport_lines_screen.dart`, `transport_line_detail.dart`, `transport_map.dart`, `live_buses.dart`, `transport_stops_screen.dart`, `stop_list_sheet.dart`, `transit_card_screen.dart`, `transit_card_sheets.dart`, `transit_card_visual.dart` | `live_buses_test.dart`, `sign_out_test.dart`, `stops_screen_test.dart`, `transport_card_test.dart`, `transport_screen_test.dart` |
| 16 | modules | [Eczaneler](modules/16-pharmacies.md) | FR-8.1, FR-8.2 | `pharmacies_screen.dart` | `nearby_places_test.dart`, `pharmacies_screen_test.dart` |
| 17 | modules | [Profil ve Ayarlar](modules/17-profile-settings.md) | FR-9.3 – FR-9.6 | `profile_store.dart`, `profile_photo_repository.dart`, `profile_screen.dart`, `profile_widgets.dart`, `profile_photo.dart`, `user_avatar.dart`, `profile_support_screens.dart` | `auth_flow_test.dart`, `profile_photo_test.dart`, `profile_screen_test.dart` |
| 18 | modules | [Kullanıcı, Rol ve Birim Yönetimi](modules/18-user-role-management.md) | FR-6.7, FR-10.1 – FR-10.4, BR-10, BR-11 | `admin_panel.dart`, `admin_widgets.dart`, `admin_management_view.dart`, `user_management_screen.dart`, `role_management_screen.dart`, `department_management_screen.dart` | `access_control_test.dart`, `admin_panel_test.dart`, `organization_test.dart` |
| 19 | modules | [İzleme ve Raporlar](modules/19-reporting.md) | FR-10.5 | `observer_panel.dart`, `observer_reports_view.dart` | `access_control_test.dart`, `observer_panel_test.dart` |
| 20 | rules | [Test ve Kalite](rules/20-testing-quality.md) | — | `flutter_test_config.dart`, `fake_backend.dart`, `fake_reports.dart`, `fake_death_notices.dart`, `fake_transit.dart`, `fake_city_content.dart`, `fake_city_today.dart`, `widget_test.dart` | `widget_test.dart` |

FR ve BR kodları [02 – Fonksiyonel Gereksinimler](../02-functional-requirements.md) belgesindedir. Dosyaların tam yolu her kümenin **Çıktılar** bölümündedir. Kodda ilk satır dosyayı üreten promptu (`// P-9.4 – Arıza Bildir ekranı`), test adları doğruladıkları kriteri (`AC-9.4 …`) gösterir.

## Geliştirme aşamaları

Promptların hangi aşamada uygulandığı:

| Aşama | Yapılan iş | Kümeler |
|---|---|---|
| 1 – Prototip ve roller | Arayüz taslağı, beş rol, katmanlı klasör yapısı | 01, 02, 03 |
| 2 – Vatandaş ekranları | Giriş ve misafir, ana sayfa, bildirim ve harita, cenaze, ulaşım, profil | 06, 08 – 10, 13 – 17 |
| 3 – Personel panelleri | Birim Yöneticisi, Saha Ekibi, Sistem Yöneticisi ve Gözlemci panelleri | 11, 12, 18, 19 |
| 4 – Firebase: kimlik ve yetki | Authentication, kullanıcı, rol ve birimlerin Firestore'a taşınması, Security Rules | 04, 05, 06, 18 |
| 5 – Firebase: talepler | Bildirimler, fotoğraf, konum, harita ve süreç adımları | 04, 09 – 13 |
| 6 – Firebase: cenaze ve şehir | Cenaze duyuruları, ulaşım, haberler, durumlar, eczaneler, gezilecek yerler | 04, 05, 07, 14 – 16 |
| 7 – Tamamlama | Logo ve açılış, hava durumu ve kurlar, profil fotoğrafı, bildirim iptali, kapatılan yetkiler | 02, 08, 10, 17 |
| 8 – Belgeler ve kalite | Belgelerin kodla eşlenmesi, testler | 20 |
