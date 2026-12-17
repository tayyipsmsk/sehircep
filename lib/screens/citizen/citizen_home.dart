import 'package:flutter/material.dart';

import 'package:kentbag/screens/citizen/citizen_map.dart';
import 'package:kentbag/screens/citizen/city_stories.dart';
import 'package:kentbag/screens/transport/transport_screen.dart';
import 'package:kentbag/screens/citizen/infrastructure_report.dart';
import 'package:kentbag/screens/profile/profile_screen.dart';
import 'package:kentbag/providers/infrastructure_requests_store.dart';
import 'package:kentbag/providers/funeral_requests_store.dart';
import 'package:kentbag/screens/funeral/funeral_services.dart';
import 'package:kentbag/screens/citizen/my_requests_screen.dart';
import 'package:kentbag/screens/citizen/notifications_screen.dart';
import 'package:kentbag/core/auth_gate.dart';
import 'package:kentbag/models/app_user.dart';
import 'package:kentbag/core/navigation.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/session_store.dart';

const _teal = Color(0xFF07575E);
const _background = Color(0xFFF1F7F6);

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  int _newsIndex = 0;
  final _pageController = PageController(viewportFraction: .94);

  static const _news = [
    (
      'Şehrimizde çevre düzenleme çalışmaları sürüyor',
      Icons.park_outlined,
      Color(0xFF92BBC4),
    ),
    (
      'Yeni Otobüs Terminali Hizmete Açıldı',
      Icons.directions_bus_rounded,
      Color(0xFF92BBC4),
    ),
    (
      'Atatürk Caddesi Bakım Çalışması',
      Icons.construction_rounded,
      Color(0xFF9BB5A4),
    ),
    (
      'Hafta Sonu Açık Hava Konseri',
      Icons.celebration_rounded,
      Color(0xFFB8A9A1),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _later(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name ekranı daha sonra hazırlanacak.')),
    );
  }

  void _openFuneralServices({bool showAnnouncements = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FuneralServicesScreen(
          onSubmit: addFuneralRequest,
          showAnnouncements: showAnnouncements,
        ),
      ),
    );
  }

  void _openFeature(String name) {
    if (name == 'Cenaze, Defin & Vefat Hizmeti') {
      _openFuneralServices();
    } else if (name == 'Ulaşım & Akıllı Durak') {
      _openTransport();
    } else {
      _later(name);
    }
  }

  void _openTransport() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransportScreen(
          onMap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CitizenMapScreen()),
          ),
          onReport: _openInfrastructureReport,
          onRequests: _openMyRequests,
          onProfile: _profile,
        ),
      ),
    );
  }

  void _profile() => requireSignIn(
    context,
    reason: SignInReason.profile,
    action: () {
      final name = SessionStore.instance.user!.name;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProfileScreen(
            name: name,
            roleLabel: 'Vatandaş hesabı',
            initials: initialsOf(name),
          ),
        ),
      );
    },
  );

  void _openInfrastructureReport() => requireSignIn(
    context,
    reason: SignInReason.report,
    action: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InfrastructureReportScreen(),
      ),
    ),
  );

  void _openMyRequests() => requireSignIn(
    context,
    reason: SignInReason.requests,
    action: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const MyRequestsScreen())),
  );

  void _openNotifications() => requireSignIn(
    context,
    reason: SignInReason.notifications,
    action: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
    ),
  );

  void _openStory(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CityStoryViewer(initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionStore.instance.user;
    return Scaffold(
      backgroundColor: _background,
      drawer: _CitizenDrawer(user: user, onFeature: _openFeature),
      body: SafeArea(
        child: Builder(
          builder: (context) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Menüyü aç',
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(Icons.menu_rounded, size: 28),
                  ),
                  const Expanded(
                    child: Text(
                      AppBrand.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _teal,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bildirimler',
                    onPressed: _openNotifications,
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                  IconButton(
                    tooltip: 'Profil',
                    onPressed: _profile,
                    icon: CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFFD9E5E5),
                      foregroundColor: const Color(0xFF18282A),
                      child: user == null
                          ? const Icon(Icons.person_outline_rounded, size: 20)
                          : Text(
                              initialsOf(user.name),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                user == null
                    ? 'Hoş geldiniz'
                    : 'Günaydın, ${user.name.split(' ').first}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _StoryButton(
                      icon: Icons.water_drop_outlined,
                      label: 'Su Kesintisi',
                      storyIndex: 0,
                      onTap: () => _openStory(0),
                    ),
                  ),
                  Expanded(
                    child: _StoryButton(
                      icon: Icons.medical_services_outlined,
                      label: 'Nöbetçi Eczane',
                      storyIndex: 1,
                      onTap: () => _openStory(1),
                    ),
                  ),
                  Expanded(
                    child: _StoryButton(
                      icon: Icons.groups_outlined,
                      label: 'Toplanma',
                      storyIndex: 2,
                      onTap: () => _openStory(2),
                    ),
                  ),
                  Expanded(
                    child: _StoryButton(
                      icon: Icons.volunteer_activism_outlined,
                      label: 'Vefat İlanı',
                      storyIndex: 3,
                      onTap: () => _openStory(3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _WeatherCard(),
              const SizedBox(height: 24),
              const _SectionHeading('Şehirdeki Gelişmeler'),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _newsIndex = index),
                  itemCount: _news.length,
                  itemBuilder: (context, index) {
                    final (title, icon, color) = _news[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 9),
                      child: _CityNewsCard(
                        title: title,
                        icon: icon,
                        color: color,
                        imageAsset: index == 0
                            ? 'assets/images/city_park.png'
                            : null,
                        onTap: () => _later('Haber detayı'),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _news.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _newsIndex == index ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _newsIndex == index
                          ? _teal
                          : const Color(0xFFB3C0C0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const _MarketTicker(),
              const SizedBox(height: 22),
              const _SectionHeading('Hızlı Erişim'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAccessCard(
                      icon: Icons.directions_bus_outlined,
                      label: 'Ulaşım & Durak',
                      onTap: _openTransport,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAccessCard(
                      icon: Icons.map_outlined,
                      label: 'Kent Rehberi',
                      onTap: () => _later('Kent rehberi'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
          child: Row(
            children: [
              _BottomItem(
                icon: Icons.home_rounded,
                label: 'Ana sayfa',
                selected: true,
                onTap: () {},
              ),
              _BottomItem(
                icon: Icons.map_outlined,
                label: 'Harita',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CitizenMapScreen(),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      button: true,
                      label: 'Arıza Bildir',
                      child: Material(
                        color: _teal,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _openInfrastructureReport,
                          child: const SizedBox(
                            width: 52,
                            height: 52,
                            child: Icon(
                              Icons.add_rounded,
                              size: 34,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text('Arıza Bildir', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              _BottomItem(
                icon: Icons.format_list_bulleted_rounded,
                label: 'İşlemlerim',
                onTap: _openMyRequests,
              ),
              _BottomItem(
                icon: Icons.person_outline_rounded,
                label: 'Profil',
                onTap: _profile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CitizenDrawer extends StatelessWidget {
  const _CitizenDrawer({required this.user, required this.onFeature});
  final AppUser? user;
  final ValueChanged<String> onFeature;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
      (Icons.medication_outlined, 'Nöbetçi Eczane'),
      (Icons.location_on_outlined, 'Acil Toplanma Alanları'),
      (Icons.spa_outlined, 'Cenaze, Defin & Vefat Hizmeti'),
      (Icons.directions_bus_outlined, 'Ulaşım & Akıllı Durak'),
      (Icons.campaign_outlined, 'Duyuru, Kesinti & Etkinlik'),
      (Icons.map_outlined, 'Kent Rehberi & Tesisler'),
      (Icons.volunteer_activism_outlined, 'Sosyal Yardım & Başvuru'),
    ];
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: _teal,
                foregroundColor: Colors.white,
                child: user == null
                    ? const Icon(Icons.person_outline_rounded)
                    : Text(
                        initialsOf(user!.name),
                        style: const TextStyle(fontSize: 22),
                      ),
              ),
              title: Text(
                user?.name ?? 'Misafir',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                user == null
                    ? 'Tüm hizmetler için giriş yapın'
                    : 'Vatandaş Hesabı',
              ),
            ),
            const Divider(indent: 20, endIndent: 20),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final (icon, label) in items)
                    ListTile(
                      leading: Icon(icon, color: _teal),
                      title: Text(label),
                      onTap: () {
                        Navigator.pop(context);
                        onFeature(label);
                      },
                    ),
                ],
              ),
            ),
            const Divider(indent: 20, endIndent: 20),
            ListTile(
              leading: Icon(
                user == null ? Icons.login_rounded : Icons.logout_rounded,
                color: _teal,
              ),
              title: Text(user == null ? 'Giriş Yap / Kayıt Ol' : 'Çıkış Yap'),
              onTap: () {
                clearFuneralRequests();
                clearInfrastructureRequests();
                returnToLogin(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w800, color: Colors.black),
  );
}

class _StoryButton extends StatelessWidget {
  const _StoryButton({
    required this.icon,
    required this.label,
    required this.storyIndex,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final int storyIndex;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: CityStoryStore.instance,
    builder: (context, _) {
      final seen = CityStoryStore.instance.isViewed(storyIndex);
      return Semantics(
        label: '$label, ${seen ? 'görüldü' : 'yeni hikâye'}',
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: Column(
            children: [
              Container(
                key: ValueKey(
                  'story_ring_${storyIndex}_${seen ? 'seen' : 'unseen'}',
                ),
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: seen ? const Color(0xFFB6C2BF) : null,
                  gradient: seen
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            Color(0xFF095A62),
                            Color(0xFF18A48F),
                            Color(0xFFE8B773),
                          ],
                        ),
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: _background,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFE4EAE7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: _teal, size: 29),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, height: 1.15),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    elevation: 2,
    shadowColor: Colors.black12,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 25),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD8E6E4)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x10000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: const Row(
      children: [
        Icon(Icons.cloud_outlined, size: 36, color: Color(0xFF4C5A5A)),
        SizedBox(width: 15),
        SizedBox(
          height: 38,
          child: VerticalDivider(color: Color(0xFFD2DDDC), thickness: 1),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hava Durumu',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 3),
              Text(
                'Şehriniz',
                style: TextStyle(fontSize: 12, color: Color(0xFF627576)),
              ),
            ],
          ),
        ),
        Text(
          '--°',
          style: TextStyle(
            color: _teal,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _MarketTicker extends StatelessWidget {
  const _MarketTicker();

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD8E6E4)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x10000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.currency_exchange_rounded, color: _teal, size: 23),
          const SizedBox(width: 7),
          const Text(
            'Döviz & Değerli\nMadenler',
            style: TextStyle(
              color: _teal,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          for (final label in ['USD', 'EUR', 'Gram Altın', 'Gram Gümüş']) ...[
            Container(
              width: 1,
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: const Color(0xFFD8E2E1),
            ),
            Text(
              '$label  -- ₺',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: _teal, size: 20),
        ],
      ),
    ),
  );
}

class _CityNewsCard extends StatelessWidget {
  const _CityNewsCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.imageAsset,
  });
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? imageAsset;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(17),
    child: Material(
      color: color,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageAsset != null)
              Positioned.fill(
                child: Image.asset(imageAsset!, fit: BoxFit.cover),
              )
            else ...[
              Positioned.fill(
                child: CustomPaint(painter: _CityIllustrationPainter(color)),
              ),
              Align(
                alignment: const Alignment(.62, -.28),
                child: Icon(
                  icon,
                  size: 60,
                  color: Colors.white.withValues(alpha: .75),
                ),
              ),
            ],
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                color: imageAsset != null
                    ? Colors.white
                    : Colors.black.withValues(alpha: .75),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: imageAsset != null ? Colors.black : Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (imageAsset != null) ...[
                      const SizedBox(height: 3),
                      const Text(
                        'Daha yeşil ve yaşanabilir bir şehir için çalışmalar…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFF627576),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CityIllustrationPainter extends CustomPainter {
  _CityIllustrationPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .28);
    canvas.drawCircle(Offset(size.width * .18, size.height * .27), 24, paint);
    paint.color = const Color(0xFF6B8F88).withValues(alpha: .65);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * .70, size.width, size.height * .3),
      paint,
    );
    paint.color = const Color(0xFF456D70).withValues(alpha: .52);
    for (var i = 0; i < 7; i++) {
      final height = 20.0 + (i % 3) * 12;
      canvas.drawRect(
        Rect.fromLTWH(
          i * size.width / 7,
          size.height * .70 - height,
          size.width / 10,
          height,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CityIllustrationPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? _teal : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : Colors.black87,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
