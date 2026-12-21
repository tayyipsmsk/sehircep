import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/citizen/notifications_screen.dart';

void main() {
  group('Tarih metinleri', () {
    test('Selamlama günün saatine göre değişir', () {
      expect(greetingFor(DateTime(2026, 12, 18, 8)), 'Günaydın');
      expect(greetingFor(DateTime(2026, 12, 18, 13)), 'İyi günler');
      expect(greetingFor(DateTime(2026, 12, 18, 19)), 'İyi akşamlar');
      expect(greetingFor(DateTime(2026, 12, 18, 23)), 'İyi geceler');
      expect(greetingFor(DateTime(2026, 12, 18, 3)), 'İyi geceler');
    });

    test('Uzun tarih Türkçe ay ve gün adıyla yazılır', () {
      expect(longDate(DateTime(2026, 12, 18)), '18 Aralık Cuma');
      expect(longDate(DateTime(2026, 1, 5)), '5 Ocak Pazartesi');
    });

    test('Göreli zaman ve gün grupları', () {
      final now = DateTime(2026, 12, 18, 15, 0);
      expect(
        relativeTime(now.subtract(const Duration(minutes: 5)), now),
        '5 dk önce',
      );
      expect(relativeTime(DateTime(2026, 12, 18, 12, 0), now), '3 saat önce');
      expect(relativeTime(DateTime(2026, 12, 17, 9, 30), now), 'Dün 09.30');
      expect(relativeTime(DateTime(2026, 12, 15, 10), now), '3 gün önce');
      expect(relativeTime(DateTime(2026, 12, 2, 10), now), '2 Aralık');
      expect(dayGroupOf(DateTime(2026, 12, 18, 1), now), 'Bugün');
      expect(dayGroupOf(DateTime(2026, 12, 17, 23), now), 'Dün');
      expect(dayGroupOf(DateTime(2026, 12, 10), now), 'Daha önce');
    });
  });

  group('Ana sayfa', () {
    setUp(
      () => SessionStore.instance.signInCitizen(
        email: 'vatandas@demo.com',
        name: 'Ayşe Yılmaz',
      ),
    );
    tearDown(SessionStore.instance.signOut);

    testWidgets('Selamlama, tarih ve il adı görünür; bozuk "--" değer yok', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
      final now = DateTime.now();
      expect(find.text('${greetingFor(now)}, Ayşe'), findsOneWidget);
      expect(find.text(longDate(now)), findsOneWidget);
      expect(find.textContaining('--'), findsNothing);
      expect(find.text('Çevre'), findsOneWidget);
    });
  });

  group('Bildirimler', () {
    setUp(
      () => SessionStore.instance.signInCitizen(email: 'vatandas@demo.com'),
    );
    tearDown(SessionStore.instance.signOut);

    testWidgets('Bildirimler gün gruplarıyla ve türleriyle listelenir', (
      tester,
    ) async {
      final now = DateTime.now();
      await tester.pumpWidget(
        MaterialApp(
          home: NotificationsScreen(
            items: [
              AppNotification(
                kind: NotificationKind.announcement,
                title: 'Eski duyuru',
                body: 'Açıklama',
                createdAt: now.subtract(const Duration(days: 4)),
              ),
              AppNotification(
                kind: NotificationKind.requestStatus,
                title: 'Yeni durum',
                body: 'Açıklama',
                createdAt: now.subtract(const Duration(minutes: 3)),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Daha önce'), findsOneWidget);
      expect(find.text('Duyuru'), findsOneWidget);
      expect(find.text('Talep'), findsOneWidget);
      // En yeni bildirim en üstte.
      expect(
        tester.getTopLeft(find.text('Yeni durum')).dy,
        lessThan(tester.getTopLeft(find.text('Eski duyuru')).dy),
      );
      expect(find.text('İşlemlerimde gör ›'), findsOneWidget);
    });

    testWidgets('Talep bildirimi İşlemlerim ekranını açar', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
      await tester.tap(find.text('Talebiniz inceleniyor'));
      await tester.pumpAndSettle();
      expect(find.byType(MyRequestsScreen), findsOneWidget);
    });

    testWidgets('Bildirim yoksa boş durum gösterilir', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: NotificationsScreen(items: [])),
      );
      expect(find.text('Henüz bildiriminiz yok'), findsOneWidget);
    });
  });
}
