import 'package:flutter/foundation.dart';

/// Vatandaşın bildirim almak isteyebileceği konular.
enum NotificationTopic {
  requestStatus(
    'Talep durumu',
    'Başvuru ve taleplerinizle ilgili durum güncellemeleri.',
  ),
  announcements(
    'Duyuru ve kesintiler',
    'Önemli duyurular, planlı çalışmalar ve kesintiler.',
  ),
  events('Etkinlikler', 'Belediyenin düzenlediği etkinlikler ve faaliyetler.'),
  nearby(
    'Yakınımdaki gelişmeler',
    'Çevrenizdeki belediye çalışmaları ve gelişmeler.',
  );

  const NotificationTopic(this.title, this.description);
  final String title;
  final String description;
}

/// Profilde girilen ek bilgiler. Ad ve e-posta oturumdaki kullanıcıda
/// (SessionStore) tutulur.
@immutable
class ProfileDetails {
  const ProfileDetails({
    this.phone = '',
    this.district = '',
    this.notifications = defaultNotifications,
  });

  static const defaultNotifications = <NotificationTopic, bool>{
    NotificationTopic.requestStatus: true,
    NotificationTopic.announcements: true,
    NotificationTopic.events: false,
    NotificationTopic.nearby: true,
  };

  final String phone;
  final String district;
  final Map<NotificationTopic, bool> notifications;

  bool isOn(NotificationTopic topic) => notifications[topic] ?? false;

  int get enabledCount => NotificationTopic.values.where(isOn).length;

  ProfileDetails copyWith({
    String? phone,
    String? district,
    Map<NotificationTopic, bool>? notifications,
  }) => ProfileDetails(
    phone: phone ?? this.phone,
    district: district ?? this.district,
    notifications: notifications ?? this.notifications,
  );
}

/// Kullanıcı başına profil bilgileri. Firebase bağlanana kadar yalnızca
/// uygulama açıkken bellekte tutulur; çıkış yapıp aynı hesapla dönülünce
/// bilgiler korunur.
class ProfileStore extends ChangeNotifier {
  ProfileStore._();
  static final instance = ProfileStore._();

  final _details = <String, ProfileDetails>{};

  ProfileDetails detailsOf(String userId) =>
      _details[userId] ?? const ProfileDetails();

  void save(String userId, ProfileDetails details) {
    _details[userId] = details;
    notifyListeners();
  }

  void setNotification(String userId, NotificationTopic topic, bool enabled) {
    final current = detailsOf(userId);
    save(
      userId,
      current.copyWith(
        notifications: {...current.notifications, topic: enabled},
      ),
    );
  }

  @visibleForTesting
  void clear() {
    _details.clear();
    notifyListeners();
  }
}
