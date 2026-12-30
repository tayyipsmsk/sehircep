// Doğrulanan kriterler: AC-1.2, AC-8.6, AC-13.1, AC-13.2, AC-13.3, AC-13.4,
//   AC-13.5

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/providers/citizen_feed_store.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/citizen/notifications_screen.dart';

import 'support/fake_backend.dart';

void main() {
  group('Tarih metinleri', () {
    test('AC-1.2 Selamlama günün saatine göre değişir', () {
      expect(greetingFor(DateTime(2026, 12, 18, 8)), 'Günaydın');
      expect(greetingFor(DateTime(2026, 12, 18, 13)), 'İyi günler');
      expect(greetingFor(DateTime(2026, 12, 18, 19)), 'İyi akşamlar');
      expect(greetingFor(DateTime(2026, 12, 18, 23)), 'İyi geceler');
      expect(greetingFor(DateTime(2026, 12, 18, 3)), 'İyi geceler');
    });

    test('AC-1.2 Uzun tarih Türkçe ay ve gün adıyla yazılır', () {
      expect(longDate(DateTime(2026, 12, 18)), '18 Aralık Cuma');
      expect(longDate(DateTime(2026, 1, 5)), '5 Ocak Pazartesi');
    });

    test('AC-1.2 Göreli zaman ve gün grupları', () {
      final now = DateTime(2026, 12, 18, 15, 0);
      expect(
        relativeTime(now.subtract(const Duration(minutes: 5)), now),
        '5 dk önce',
      );
      expect(relativeTime(DateTime(2026, 12, 18, 12, 0), now), '3 saat önce');
      expect(relativeTime(DateTime(2026, 12, 17, 9, 30), now), 'Dün 09.30');
      expect(relativeTime(DateTime(2026, 12, 15, 10), now), '3 gün önce');
      // 48 saat dolmamış olsa da dünden önceki gün 2 gün öncedir.
      expect(relativeTime(DateTime(2026, 12, 16, 23, 50), now), '2 gün önce');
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

    testWidgets(
      'AC-8.6 Selamlama, tarih ve il adı görünür; bozuk "--" değer yok',
      (tester) async {
        await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
        await tester.pumpAndSettle();
        final now = DateTime.now();
        expect(find.text('${greetingFor(now)}, Ayşe'), findsOneWidget);
        expect(find.text(longDate(now)), findsOneWidget);
        expect(find.textContaining('--'), findsNothing);
        expect(find.text('Çevre'), findsOneWidget);
      },
    );
  });

  group('Bildirimler', () {
    setUp(
      () => SessionStore.instance.signInCitizen(email: 'vatandas@demo.com'),
    );
    tearDown(SessionStore.instance.signOut);

    const citizenId = 'citizen-vatandas@demo.com';
    void send(
      String id, {
      required NotificationKind kind,
      required String title,
      required Duration ago,
    }) => FakeBackend.reports.notifications.send(
      citizenId,
      AppNotification(
        id: id,
        kind: kind,
        title: title,
        body: 'Açıklama',
        createdAt: DateTime.now().subtract(ago),
        reportId: 'demo-pavement',
      ),
    );

    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'AC-13.1 Bildirimler gün gruplarıyla ve türleriyle listelenir',
      (tester) async {
        send(
          'n1',
          kind: NotificationKind.announcement,
          title: 'Eski duyuru',
          ago: const Duration(days: 4),
        );
        send(
          'n2',
          kind: NotificationKind.requestStatus,
          title: 'Yeni durum',
          ago: const Duration(minutes: 3),
        );
        await open(tester);
        expect(find.text('Daha önce'), findsOneWidget);
        expect(find.text('Duyuru'), findsOneWidget);
        expect(find.text('Talep'), findsOneWidget);
        // En yeni bildirim en üstte.
        expect(
          tester.getTopLeft(find.text('Yeni durum')).dy,
          lessThan(tester.getTopLeft(find.text('Eski duyuru')).dy),
        );
        expect(find.text('Bildirimi aç ›'), findsOneWidget);
      },
    );

    testWidgets('AC-13.2 Talep bildirimi okundu sayılır ve kaydı açar', (
      tester,
    ) async {
      send(
        'n1',
        kind: NotificationKind.fieldTeam,
        title: 'Saha ekibi atandı',
        ago: const Duration(hours: 1),
      );
      await open(tester);
      expect(CitizenFeedStore.instance.unreadCount, 1);
      await tester.tap(find.text('Saha ekibi atandı'));
      await tester.pumpAndSettle();
      expect(find.byType(MapReportDetailScreen), findsOneWidget);
      expect(find.text('Kaldırım onarımı'), findsOneWidget);
      expect(CitizenFeedStore.instance.unreadCount, 0);
    });

    testWidgets('AC-13.3 Okunmamış sayısı ana sayfadaki zilde görünür', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Bildirimler'), findsOneWidget);
      for (final id in ['n1', 'n2']) {
        send(
          id,
          kind: NotificationKind.requestStatus,
          title: 'Durum $id',
          ago: const Duration(minutes: 1),
        );
      }
      await tester.pumpAndSettle();
      expect(find.byTooltip('Bildirimler, 2 okunmamış'), findsOneWidget);
      await tester.tap(find.byTooltip('Bildirimler, 2 okunmamış'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tümünü okundu say'));
      await tester.pumpAndSettle();
      expect(CitizenFeedStore.instance.unreadCount, 0);
      expect(find.text('Tümünü okundu say'), findsNothing);
    });

    testWidgets('AC-13.4 Profilde kapatılan konunun bildirimi gösterilmez', (
      tester,
    ) async {
      send(
        'n1',
        kind: NotificationKind.requestStatus,
        title: 'Yeni durum',
        ago: const Duration(minutes: 1),
      );
      await open(tester);
      expect(find.text('Yeni durum'), findsOneWidget);
      await ProfileStore.instance.setNotification(
        citizenId,
        NotificationTopic.requestStatus,
        false,
      );
      addTearDown(ProfileStore.instance.clear);
      await tester.pumpAndSettle();
      expect(find.text('Yeni durum'), findsNothing);
    });

    testWidgets('AC-13.5 Bildirim yoksa boş durum gösterilir', (tester) async {
      await open(tester);
      expect(find.text('Henüz bildiriminiz yok'), findsOneWidget);
    });
  });
}
