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
import 'package:sehircep/widgets/now_builder.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';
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

  /// Telefonda beşinci halkanın bir bölümü görünür; satırın kaydırılabildiği
  /// anlaşılır.
  static const _ringWidth = 78.0;

  @override
  void dispose() {
    _pageController.dispose();
    _news.dispose();
    _status.dispose();
    super.dispose();
  }

  void _later(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name ekranı daha sonra hazırlanacak.')),
    );
  }

  void _openFuneralServices() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FuneralServicesScreen()),
    );
  }

  void _openFeature(String name) {
    switch (name) {
      case 'Cenaze, Defin & Vefat Hizmeti':
        _openFuneralServices();
      case 'Ulaşım & Akıllı Durak':
        _openTransport();
      case 'Gelişmeler & Etkinlikler':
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
      default:
        _later(name);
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
      (Icons.medication_outlined, pharmaciesTitle),
      (Icons.location_on_outlined, 'Acil Toplanma Alanları'),
      (Icons.spa_outlined, 'Cenaze, Defin & Vefat Hizmeti'),
      (Icons.directions_bus_outlined, 'Ulaşım & Akıllı Durak'),
      (Icons.campaign_outlined, 'Gelişmeler & Etkinlikler'),
      (Icons.photo_camera_outlined, discoverTitle),
      (Icons.map_outlined, guideTitle),
      (Icons.apartment_rounded, facilitiesTitle),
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
    decoration: _cardDecoration,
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
