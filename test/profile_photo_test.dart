// Doğrulanan kriterler: AC-17.6

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sehircep/app.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/profile/profile_photo.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/services/photo_service.dart';
import 'package:sehircep/widgets/user_avatar.dart';

import 'support/fake_backend.dart';

void main() {
  final citizen = demoAccounts.firstWhere((u) => u.role == UserRole.citizen);

  setUp(ProfileStore.instance.clear);
  tearDown(SessionStore.instance.signOut);

  /// Kullanıcının önceki oturumuyla uygulamayı açar.
  Future<void> openApp(WidgetTester tester, AppUser user) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    FakeBackend.auth.restoredUserId = user.id;
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
  }

  Future<void> openProfile(WidgetTester tester) async {
    SessionStore.instance.signIn(citizen);
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          name: citizen.name,
          roleLabel: 'Vatandaş hesabı',
          initials: 'A',
        ),
      ),
    );
  }

  Finder button() => find.byType(ProfilePhotoButton);

  /// Dairede görünen fotoğraf; baş harf görünüyorsa `null`.
  ImageProvider? shown(WidgetTester tester, [Finder? within]) => tester
      .widget<CircleAvatar>(
        find.descendant(
          of: within ?? find.byType(UserAvatar).first,
          matching: find.byType(CircleAvatar),
        ),
      )
      .foregroundImage;

  testWidgets('AC-17.6 Galeriden seçilen fotoğraf yerleştirilip kaydedilir', (
    tester,
  ) async {
    await openProfile(tester);
    expect(shown(tester, button()), isNull);
    await tester.tap(button());
    await tester.pumpAndSettle();
    expect(find.text('Fotoğraf çek'), findsOneWidget);
    expect(find.text('Fotoğrafı kaldır'), findsNothing);

    await tester.tap(find.text('Galeriden seç'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoCropScreen), findsOneWidget);
    expect(
      find.textContaining('Profil fotoğrafınızı yalnızca siz görürsünüz.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(FakeBackend.photoPicker.picked, [PhotoSource.gallery]);
    expect(FakeBackend.profilePhotos.saved[citizen.id], testPhoto);
    expect(shown(tester, button()), MemoryImage(testPhoto));
    expect(find.text('Profil fotoğrafınız güncellendi.'), findsOneWidget);
  });

  testWidgets(
    'AC-17.6 Fotoğraf ortadan başlar; sürükleme ve yakınlaştırma kesilen '
    'kareyi değiştirir',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final photo = img.encodeJpg(img.Image(width: 960, height: 640));
      late BuildContext page;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              page = context;
              return const SizedBox();
            },
          ),
        ),
      );
      Future<PhotoCrop?> crop(Future<void> Function() move) async {
        final result = Navigator.of(page).push<PhotoCrop>(
          MaterialPageRoute(builder: (_) => PhotoCropScreen(photo: photo)),
        );
        await tester.pumpAndSettle();
        await move();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kaydet'));
        await tester.pumpAndSettle();
        return result;
      }

      final centered = (await crop(() async {}))!;
      expect((centered.left, centered.top, centered.side), (160, 0, 640));

      // Sağa sürüklenince fotoğrafın sol kenarında durur.
      final dragged = (await crop(
        () => tester.drag(find.byType(InteractiveViewer), const Offset(600, 0)),
      ))!;
      expect((dragged.left, dragged.top, dragged.side), (0, 0, 640));

      final zoomed = (await crop(() async {
        final middle = tester.getCenter(find.byType(InteractiveViewer));
        final left = await tester.startGesture(middle - const Offset(40, 0));
        final right = await tester.startGesture(middle + const Offset(40, 0));
        await left.moveTo(middle - const Offset(80, 0));
        await right.moveTo(middle + const Offset(80, 0));
        await left.up();
        await right.up();
      }))!;
      expect(zoomed.side, inInclusiveRange(300, 420));
      expect(zoomed.left, greaterThan(160));
      expect(zoomed.left + zoomed.side, lessThan(800));
    },
  );

  testWidgets('AC-17.6 Yerleştirmeden vazgeçilirse hiçbir şey değişmez', (
    tester,
  ) async {
    await openProfile(tester);
    await tester.tap(button());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotoğraf çek'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Vazgeç'));
    await tester.pumpAndSettle();
    expect(FakeBackend.photoPicker.picked, [PhotoSource.camera]);
    expect(FakeBackend.profilePhotos.saved, isEmpty);
    expect(shown(tester, button()), isNull);
  });

  testWidgets('AC-17.6 Fotoğraf kaldırılınca baş harf geri gelir', (
    tester,
  ) async {
    await ProfileStore.instance.savePhoto(citizen.id, testPhoto);
    await openProfile(tester);
    expect(shown(tester, button()), isNotNull);
    await tester.tap(button());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotoğrafı kaldır'));
    await tester.pumpAndSettle();
    expect(FakeBackend.profilePhotos.saved, isEmpty);
    expect(shown(tester, button()), isNull);
    expect(find.text('Profil fotoğrafınız kaldırıldı.'), findsOneWidget);
  });

  testWidgets('AC-17.6 Kaydedilemezse eski fotoğraf kalır ve nedeni yazar', (
    tester,
  ) async {
    final old = img.encodeJpg(img.Image(width: 4, height: 4));
    await ProfileStore.instance.savePhoto(citizen.id, old);
    await openProfile(tester);
    FakeBackend.photoPicker.failure = const AppFailure('Kamera izni kapalı.');
    await tester.tap(button());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotoğraf çek'));
    await tester.pumpAndSettle();
    expect(find.text('Kamera izni kapalı.'), findsOneWidget);

    FakeBackend.photoPicker.failure = null;
    FakeBackend.profilePhotos.failNext = const AppFailure('Bağlantı yok.');
    await tester.tap(button());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galeriden seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı yok.'), findsOneWidget);
    expect(shown(tester, button()), MemoryImage(old));
  });

  for (final role in [UserRole.citizen, UserRole.fieldTeam]) {
    testWidgets(
      'AC-17.6 ${role.label}: kayıtlı fotoğraf üst çubukta da görünür',
      (tester) async {
        final user = demoAccounts.firstWhere((u) => u.role == role);
        FakeBackend.profilePhotos.saved[user.id] = testPhoto;
        await openApp(tester, user);
        expect(shown(tester), MemoryImage(testPhoto));
      },
    );
  }

  testWidgets('AC-17.6 Personel fotoğrafını Hesabım sekmesinden ekler', (
    tester,
  ) async {
    final user = demoAccounts.firstWhere((u) => u.role == UserRole.observer);
    await openApp(tester, user);
    await tester.tap(find.byTooltip('Hesabım'));
    await tester.pumpAndSettle();
    await tester.tap(button());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galeriden seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(FakeBackend.profilePhotos.saved.keys, [user.id]);
    expect(shown(tester), MemoryImage(testPhoto));
  });

  testWidgets(
    'AC-17.6 Fotoğraf okunamazsa giriş engellenmez, baş harf görünür',
    (tester) async {
      FakeBackend.profilePhotos.failNext = const AppFailure('Bağlantı yok.');
      await openApp(tester, citizen);
      expect(find.byTooltip('Profil'), findsOneWidget);
      expect(shown(tester), isNull);
    },
  );

  test(
    'AC-17.6 Çıkıştan sonra gelen fotoğraf gösterilmez ve bellekte kalmaz',
    () async {
      final slow = Completer<void>();
      FakeBackend.profilePhotos
        ..saved[citizen.id] = testPhoto
        ..delay = slow.future;
      SessionStore.instance.signIn(citizen);
      final loading = ProfileStore.instance.loadPhoto(citizen.id);
      SessionStore.instance.signOut();
      slow.complete();
      await loading;
      expect(ProfileStore.instance.photoOf(citizen.id), isNull);

      FakeBackend.profilePhotos.delay = null;
      await ProfileStore.instance.loadPhoto(citizen.id);
      expect(ProfileStore.instance.photoOf(citizen.id), testPhoto);
      expect(ProfileStore.instance.photoOf('başka biri'), isNull);
    },
  );
}
