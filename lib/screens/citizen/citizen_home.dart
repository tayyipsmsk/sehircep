// P-8.3 – Ana sayfa

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:sehircep/screens/citizen/citizen_map.dart';
import 'package:sehircep/screens/citizen/city_guide_screen.dart';
import 'package:sehircep/screens/citizen/city_info_screen.dart';
import 'package:sehircep/screens/citizen/city_places_screen.dart';
import 'package:sehircep/screens/citizen/city_stories.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/citizen/news_detail_screen.dart';
import 'package:sehircep/screens/citizen/news_screen.dart';
import 'package:sehircep/screens/citizen/pharmacies_screen.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';
import 'package:sehircep/screens/citizen/home_live_cards.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/providers/citizen_feed_store.dart';
import 'package:sehircep/providers/city_status.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/citizen/notifications_screen.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/now_builder.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';
import 'package:sehircep/widgets/user_avatar.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/core/navigation.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/city_content_repository.dart';

const _teal = AppBrand.primaryDark;
const _background = AppBrand.background;

/// Ana sayfada gösterilen haber sayısı; tamamı haber listesindedir.
const _homeNewsCount = 5;

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  int _newsIndex = 0;
  final _pageController = PageController(viewportFraction: .94);

  final _news = LiveData(
    () => CityContentRepository.instance.watchNews(limit: _homeNewsCount),
  );
  final _status = CityStatus();

  /// Oturumdaki kişi; misafirde `null`.
  AppUser? _user = SessionStore.instance.user;

  /// Telefonda beşinci halkanın bir bölümü görünür; satırın kaydırılabildiği
  /// anlaşılır.
  static const _ringWidth = 78.0;

  @override
  void initState() {
    super.initState();
    SessionStore.instance.addListener(_showUser);
  }

  /// Profilde değişen ad, açık duran ana sayfaya da yansır. Çıkışta ekran
  /// kapanırken misafir görünümüne dönmez.
  void _showUser() {
    final user = SessionStore.instance.user;
    if (user != null) setState(() => _user = user);
  }

  @override
  void dispose() {
    SessionStore.instance.removeListener(_showUser);
    _pageController.dispose();
    _news.dispose();
    _status.dispose();
    super.dispose();
  }

  void _openFuneralServices() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FuneralServicesScreen()),
    );
  }

  void _openFeature(String name) {
    switch (name) {
      case _funeralTitle:
        _openFuneralServices();
      case 'Ulaşım & Akıllı Durak':
        _openTransport();
      case newsTitle:
        _openAllNews();
      case pharmaciesTitle:
        _open(const PharmaciesScreen());
      case 'Acil Toplanma Alanları':
        _openInfo(StoryChannel.assembly, name);
      case discoverTitle:
        _open(const CityPlacesScreen(PlaceGroup.sight));
      case facilitiesTitle:
        _open(const CityPlacesScreen(PlaceGroup.facility));
      case guideTitle:
        _open(const CityGuideScreen());
    }
  }

  void _open(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  void _openAllNews() => _open(const NewsScreen());

  void _openInfo(StoryChannel channel, String title) =>
      _open(CityInfoScreen(channel: channel, title: title));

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
    permission: Permission.createRequests,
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

  /// Halkanın durumlarını açar; yüklenememişse yeniden dener.
  void _openRing(StoryChannel channel) {
    final now = NowBuilder.now();
    final stories = _status.storiesOf(channel, now);
    if (stories == null) {
      _status.retry(channel);
      return;
    }
    // Süresi tam dokunulurken doldu; halka birazdan kalkar.
    if (stories.isEmpty) return;
    final rings = [
      for (final other in StoryChannel.values)
        if (_status.storiesOf(other, now) case final list? when list.isNotEmpty)
          list,
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CityStoryViewer(
          rings: rings,
          initialRing: rings.indexWhere((ring) => ring.first.channel == channel),
        ),
      ),
    );
  }

  void _retryContent() {
    if (_news.error != null) _news.retry();
    _status.retryFailed();
  }

  /// Durum halkaları. Halka, durum yayımlanınca oluşur ve süresi dolunca
  /// kalkar; hiç durum yokken yer kaplamaz. Ekrana sığmayanlar yana
  /// kaydırılarak görülür.
  Widget _storyRow(DateTime now) {
    final rings = [
      for (final channel in StoryChannel.values)
        if (_status.storiesOf(channel, now) case final stories
            when stories == null || stories.isNotEmpty)
          _StoryRing(
            channel: channel,
            stories: stories,
            failed: _status.errorOf(channel) != null,
            onTap: () => _openRing(channel),
          ),
    ];
    if (rings.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Halkalar sayfanın kenar boşluğunda kesilmez.
        clipBehavior: Clip.none,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final ring in rings) SizedBox(width: _ringWidth, child: ring),
          ],
        ),
      ),
    );
  }

  /// Haber kaydırıcısı ya da yükleniyor, hata ve boş durumları.
  Widget _newsArea() {
    final news = _news.value;
    if (news == null) {
      final error = _news.error;
      return _NewsNotice(
        icon: error == null ? null : Icons.cloud_off_rounded,
        text: error ?? 'Haberler yükleniyor…',
        onRetry: error == null ? null : _retryContent,
      );
    }
    if (news.isEmpty) {
      return const _NewsNotice(
        icon: Icons.newspaper_outlined,
        text: 'Henüz haber yok. Belediyenin duyuruları burada görünecek.',
      );
    }
    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) => setState(() => _newsIndex = index),
      itemCount: news.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(right: 9),
        child: _CityNewsCard(
          news[index],
          onTap: () => openNews(context, news[index]),
        ),
      ),
    );
  }

  Widget _newsDots() {
    final count = _news.value?.length ?? 0;
    // Yayından kalkan haberle liste kısalırsa son nokta seçili kalır.
    final selected = _newsIndex < count ? _newsIndex : count - 1;
    return SizedBox(
      height: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 0; index < count; index++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: selected == index ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: selected == index ? _teal : const Color(0xFFB3C0C0),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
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
                          const SmartCityLogo(size: 32),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              AppBrand.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: SmartCityLogo.ink,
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
                            icon: user == null
                                ? const CircleAvatar(
                                    radius: 18,
                                    backgroundColor: Color(0xFFD9E5E5),
                                    foregroundColor: Color(0xFF18282A),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      size: 20,
                                    ),
                                  )
                                : UserAvatar(
                                    initials: initialsOf(user.name),
                                    role: user.role,
                                    userId: user.id,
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
                          const WeatherBadge(),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ListenableBuilder(
                        listenable: _status,
                        builder: (context, _) =>
                            NowBuilder(builder: (_, now) => _storyRow(now)),
                      ),
                      _SectionHeading(newsTitle, onAll: _openAllNews),
                      const SizedBox(height: 4),
                      Expanded(
                        child: _MinIntrinsicHeight(
                          height: _newsMinHeight,
                          child: ListenableBuilder(
                            listenable: _news,
                            builder: (context, _) => _newsArea(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListenableBuilder(
                        listenable: _news,
                        builder: (context, _) => _newsDots(),
                      ),
                      const SizedBox(height: 18),
                      const MarketTicker(),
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

/// Sol menüde Cenaze Hizmetleri sayfasının adı.
const _funeralTitle = 'Cenaze Hizmetleri';

/// Vatandaşın sol menüsü. Üstte ihtiyaç anında açılan hizmetler, altta şehri
/// tanıtan bölümler durur. Her madde, açtığı sayfayla aynı adı taşır.
class _CitizenDrawer extends StatelessWidget {
  const _CitizenDrawer({required this.user, required this.onFeature});
  final AppUser? user;
  final ValueChanged<String> onFeature;

  static const _groups = <(String, List<(IconData, String)>)>[
    (
      'Hizmetler',
      [
        (Icons.directions_bus_outlined, 'Ulaşım & Akıllı Durak'),
        (Icons.medication_outlined, pharmaciesTitle),
        (Icons.location_on_outlined, 'Acil Toplanma Alanları'),
        (Icons.spa_outlined, _funeralTitle),
      ],
    ),
    (
      'Şehir Yaşamı',
      [
        (Icons.campaign_outlined, newsTitle),
        (Icons.map_outlined, guideTitle),
        (Icons.photo_camera_outlined, discoverTitle),
        (Icons.apartment_rounded, facilitiesTitle),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: Colors.white,
    child: SafeArea(
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            leading: user == null
                ? const CircleAvatar(
                    radius: 25,
                    backgroundColor: _teal,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.person_outline_rounded),
                  )
                : UserAvatar(
                    initials: initialsOf(user!.name),
                    role: user!.role,
                    userId: user!.id,
                    radius: 25,
                  ),
            title: Text(
              user?.name ?? 'Misafir',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(
              user == null
                  ? 'Tüm hizmetler için giriş yapın'
                  : 'Vatandaş Hesabı',
              style: const TextStyle(color: AppBrand.muted, fontSize: 13),
            ),
          ),
          const _DrawerDivider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                for (final (index, (title, items)) in _groups.indexed) ...[
                  if (index > 0) const SizedBox(height: 6),
                  _DrawerGroupLabel(title),
                  for (final (icon, label) in items)
                    _DrawerItem(
                      icon: icon,
                      label: label,
                      onTap: () {
                        Navigator.pop(context);
                        onFeature(label);
                      },
                    ),
                ],
              ],
            ),
          ),
          const _DrawerDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _DrawerItem(
              icon: user == null ? Icons.login_rounded : Icons.logout_rounded,
              label: user == null ? 'Giriş Yap / Kayıt Ol' : 'Çıkış Yap',
              onTap: () => returnToLogin(context),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DrawerDivider extends StatelessWidget {
  const _DrawerDivider();
  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    thickness: 1,
    indent: 20,
    endIndent: 20,
    color: AppBrand.cardBorder,
  );
}

/// Menüdeki grubun küçük başlığı, ör. "Hizmetler".
class _DrawerGroupLabel extends StatelessWidget {
  const _DrawerGroupLabel(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppBrand.muted,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: .2,
        ),
      ),
    ),
  );
}

/// Menü satırı; simgesi Profil ve Hesabım sayfalarındaki satırlarla aynıdır.
class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    minTileHeight: 50,
    minVerticalPadding: 5,
    horizontalTitleGap: 14,
    leading: TintedIcon(icon, size: 38),
    title: Text(
      label,
      style: const TextStyle(
        color: AppBrand.ink,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    ),
    onTap: onTap,
  );
}

/// Bölüm başlığı ve bölümün tamamını açan "Tümü" düğmesi.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title, {required this.onAll});
  final String title;
  final VoidCallback onAll;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      TextButton(
        onPressed: onAll,
        style: TextButton.styleFrom(
          foregroundColor: _teal,
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        child: const Text('Tümü'),
      ),
    ],
  );
}

/// Haber alanının yükleniyor, hata ve boş görünümü.
class _NewsNotice extends StatelessWidget {
  const _NewsNotice({required this.text, this.icon, this.onRetry});
  final String text;

  /// Boşsa dönen gösterge görünür.
  final IconData? icon;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    decoration: homeCardDecoration,
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon == null)
            const SizedBox.square(
              dimension: 26,
              child: CircularProgressIndicator(strokeWidth: 3, color: _teal),
            )
          else
            Icon(icon, size: 32, color: _teal),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppBrand.muted, height: 1.35),
          ),
          if (onRetry != null)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: const Text('Tekrar dene'),
            ),
        ],
      ),
    ),
  );
}

/// Durum halkası: yeni durum varken renkli, hepsi görülünce gridir. Durumlar
/// yüklenirken adsız ve soluk bir daire yerini tutar.
class _StoryRing extends StatelessWidget {
  const _StoryRing({
    required this.channel,
    required this.stories,
    required this.failed,
    required this.onTap,
  });

  final StoryChannel channel;

  /// Yüklenene kadar `null`.
  final List<CityStory>? stories;
  final bool failed;
  final VoidCallback onTap;

  static const _new = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF095A62), Color(0xFF18A48F), Color(0xFFE8B773)],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: CityStoryStore.instance,
    builder: (context, _) {
      final stories = this.stories;
      final (state, description) = switch (stories) {
        null when failed => ('failed', 'yüklenemedi, yeniden denemek için dokunun'),
        null => ('pending', 'yükleniyor'),
        _ when stories.every(CityStoryStore.instance.isSeen) => (
          'seen',
          '${stories.length} durum, görüldü',
        ),
        _ => ('unseen', '${stories.length} durum, yenisi var'),
      };
      final filled = state == 'seen' || state == 'unseen';
      return Semantics(
        label: '${channel.label}, $description',
        button: state != 'pending',
        excludeSemantics: true,
        onTap: state == 'pending' ? null : onTap,
        child: InkWell(
          onTap: state == 'pending' ? null : onTap,
          borderRadius: BorderRadius.circular(40),
          child: Column(
            children: [
              Container(
                key: ValueKey('story_ring_${channel.name}_$state'),
                width: 66,
                height: 66,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: state == 'seen' ? const Color(0xFFB6C2BF) : null,
                  gradient: state == 'unseen' ? _new : null,
                  border: filled
                      ? null
                      : Border.all(color: const Color(0xFFCBD8D5), width: 1.5),
                ),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: _background,
                    shape: BoxShape.circle,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: filled ? const Color(0xFFE4EAE7) : null,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        switch (state) {
                          'failed' => Icons.refresh_rounded,
                          'pending' => null,
                          _ => channel.icon,
                        },
                        color: filled ? _teal : const Color(0xFF9DB0AE),
                        size: 29,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                state == 'pending' ? '' : channel.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.15,
                  color: filled ? null : AppBrand.muted,
                ),
              ),
            ],
          ),
        ),
      );
    },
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

class _CityNewsCard extends StatelessWidget {
  const _CityNewsCard(this.news, {required this.onTap});
  final NewsItem news;
  final VoidCallback onTap;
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
          Expanded(child: NewsImage(news)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: ContentTag(news.category.label)),
                    const SizedBox(width: 8),
                    Text(
                      nearDay(news.publishedAt, DateTime.now()),
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  news.title,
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
