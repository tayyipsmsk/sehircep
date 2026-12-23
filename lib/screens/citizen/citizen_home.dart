import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:sehircep/screens/citizen/citizen_map.dart';
import 'package:sehircep/screens/citizen/city_stories.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/providers/citizen_feed_store.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/citizen/notifications_screen.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/core/navigation.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';

const _teal = AppBrand.primaryDark;
const _background = AppBrand.background;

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
      'Çevre',
      Icons.park_outlined,
      Color(0xFF92BBC4),
    ),
    (
      'Yeni Otobüs Terminali Hizmete Açıldı',
      'Ulaşım',
      Icons.directions_bus_rounded,
      Color(0xFF92BBC4),
    ),
    (
      'Atatürk Caddesi Bakım Çalışması',
      'Yol Çalışması',
      Icons.construction_rounded,
      Color(0xFF9BB5A4),
    ),
    (
      'Hafta Sonu Açık Hava Konseri',
      'Etkinlik',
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
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: _background,
      drawer: _CitizenDrawer(user: user, onFeature: _openFeature),
      body: SafeArea(
        child: Builder(
          // Sayfa tek ekrana sığar: haber kartı kalan boşluğu doldurur.
          // Ekran çok kısaysa (küçük telefon, büyük yazı boyutu) içerik
          // kesilmesin diye sayfa kaydırılabilir olur.
          builder: (context) => CustomScrollView(
            primary: false,
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Menüyü aç',
                            onPressed: () => Scaffold.of(context).openDrawer(),
                            icon: const Icon(Icons.menu_rounded, size: 28),
                          ),
                          const SmartCityLogo(size: 26),
                          const SizedBox(width: 8),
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
                          ListenableBuilder(
                            listenable: CitizenFeedStore.instance,
                            builder: (context, _) {
                              final unread =
                                  CitizenFeedStore.instance.unreadCount;
                              return IconButton(
                                tooltip: unread == 0
                                    ? 'Bildirimler'
                                    : 'Bildirimler, $unread okunmamış',
                                onPressed: _openNotifications,
                                icon: Badge.count(
                                  count: unread,
                                  isLabelVisible: unread > 0,
                                  child: const Icon(
                                    Icons.notifications_none_rounded,
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            tooltip: 'Profil',
                            onPressed: _profile,
                            icon: CircleAvatar(
                              radius: 18,
                              backgroundColor: const Color(0xFFD9E5E5),
                              foregroundColor: const Color(0xFF18282A),
                              child: user == null
                                  ? const Icon(
                                      Icons.person_outline_rounded,
                                      size: 20,
                                    )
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
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Selamlama günün saatine ve ada göre
                                // uzayabilir; iki satıra taşıp sayfayı
                                // kaydırılabilir yapmasın diye tek satırda
                                // kalır, gerekirse biraz küçülür.
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    user == null
                                        ? 'Hoş geldiniz'
                                        : '${greetingFor(now)}, '
                                              '${user.name.split(' ').first}',
                                    maxLines: 1,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: AppBrand.ink,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  longDate(now),
                                  style: const TextStyle(
                                    color: AppBrand.muted,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          const _WeatherBadge(),
                        ],
                      ),
                      const SizedBox(height: 18),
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
                      const SizedBox(height: 22),
                      const _SectionHeading('Şehirdeki Gelişmeler'),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _MinIntrinsicHeight(
                          height: _newsMinHeight,
                          child: PageView.builder(
                            controller: _pageController,
                            onPageChanged: (index) =>
                                setState(() => _newsIndex = index),
                            itemCount: _news.length,
                            itemBuilder: (context, index) {
                              final (title, category, icon, color) =
                                  _news[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 9),
                                child: _CityNewsCard(
                                  title: title,
                                  category: category,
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
                      const SizedBox(height: 18),
                      const _MarketTicker(),
                    ],
                  ),
                ),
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
              onTap: () => returnToLogin(context),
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
    style: const TextStyle(
      color: AppBrand.ink,
      fontSize: 19,
      fontWeight: FontWeight.w800,
    ),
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

/// Selamlamanın yanındaki kısa hava durumu; değer veri adımında gelecek.
class _WeatherBadge extends StatelessWidget {
  const _WeatherBadge();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Hava durumu, ${AppBrand.cityName}',
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      decoration: _cardDecoration,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wb_cloudy_outlined, color: _teal, size: 26),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ValuePlaceholder(width: 34, height: 16),
              SizedBox(height: 5),
              Text(
                AppBrand.cityName,
                style: TextStyle(fontSize: 11, color: AppBrand.muted),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Döviz ve değerli maden şeridi; her değer kendi kutusunda.
class _MarketTicker extends StatelessWidget {
  const _MarketTicker();

  @override
  Widget build(BuildContext context) => Container(
    decoration: _cardDecoration,
    padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 14),
          child: Row(
            children: [
              Icon(Icons.currency_exchange_rounded, color: _teal, size: 18),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Döviz & Değerli Madenler',
                  style: TextStyle(
                    color: AppBrand.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Row(
            children: [
              for (final (index, label) in const [
                'USD',
                'EUR',
                'Gram Altın',
                'Gram Gümüş',
              ].indexed) ...[
                if (index > 0)
                  Container(
                    width: 1,
                    height: 30,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: AppBrand.cardBorder,
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: const TextStyle(
                            color: AppBrand.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const _ValuePlaceholder(width: 40, height: 12),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Haber kaydırıcısının en az alacağı yükseklik. Sayfa bu değere göre
/// içeriğin ekrana sığıp sığmadığına, yani kaydırma gerekip gerekmediğine
/// karar verir.
const _newsMinHeight = 190.0;

/// Kaydırıcı gibi kendi boyunu bildiremeyen bir öğeye sabit bir en küçük
/// yükseklik bildirir; asıl boyu yine de bulunduğu alana göre belirlenir.
class _MinIntrinsicHeight extends SingleChildRenderObjectWidget {
  const _MinIntrinsicHeight({required this.height, required super.child});
  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMinIntrinsicHeight(height);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMinIntrinsicHeight renderObject,
  ) => renderObject.height = height;
}

class _RenderMinIntrinsicHeight extends RenderProxyBox {
  _RenderMinIntrinsicHeight(this._height);
  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height;
  @override
  double computeMaxIntrinsicHeight(double width) => _height;
  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
}

final _cardDecoration = BoxDecoration(
  color: AppBrand.card,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppBrand.cardBorder),
);

class _ValuePlaceholder extends StatelessWidget {
  const _ValuePlaceholder({required this.width, required this.height});
  final double width;
  final double height;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Bilgi yükleniyor',
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFDDE7E6),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    ),
  );
}

class _CityNewsCard extends StatelessWidget {
  const _CityNewsCard({
    required this.title,
    required this.category,
    required this.icon,
    required this.color,
    required this.onTap,
    this.imageAsset,
  });
  final String title;
  final String category;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? imageAsset;
  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppBrand.cardBorder),
    ),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: imageAsset != null
                ? Image.asset(imageAsset!, fit: BoxFit.cover)
                : ColoredBox(
                    color: color,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: _CityIllustrationPainter(color)),
                        Align(
                          alignment: const Alignment(.62, -.2),
                          child: Icon(
                            icon,
                            size: 54,
                            color: Colors.white.withValues(alpha: .8),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppBrand.softTint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      color: _teal,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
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
