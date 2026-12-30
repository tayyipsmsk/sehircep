// P-7.6 – Yakındaki yerler listesi ve Acil Toplanma Alanları

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_content.dart';
import 'package:sehircep/providers/city_status.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/citizen/nearby_place_list.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/now_builder.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Menüdeki Acil Toplanma Alanları sayfası. Aynı halkanın durumlarını, süreyle
/// kapanmayan bir sayfada gösterir; yerler kullanıcıya uzaklığına göre
/// sıralanır.
class CityInfoScreen extends StatefulWidget {
  const CityInfoScreen({super.key, required this.channel, required this.title});

  final StoryChannel channel;
  final String title;

  @override
  State<CityInfoScreen> createState() => _CityInfoScreenState();
}

class _CityInfoScreenState extends State<CityInfoScreen> {
  final _status = CityStatus();

  @override
  void dispose() {
    _status.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(widget.title),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListenableBuilder(
            listenable: _status,
            builder: (context, _) => NowBuilder(
              builder: (context, now) => ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: _content(now),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content(DateTime now) {
    final channel = widget.channel;
    final stories = _status.storiesOf(channel, now);
    if (stories == null) {
      return [
        if (_status.errorOf(channel) case final message?)
          ErrorRetryView(
            message: message,
            onRetry: () => _status.retry(channel),
          )
        else
          const LoadingView(),
      ];
    }
    if (stories.isEmpty) {
      return [
        EmptyStateView(
          icon: channel.icon,
          title: 'Şu an yeni durum yok',
          message: _status.emptyText(channel, now),
        ),
      ];
    }
    return [
      ChannelBanner(channel),
      for (final story in stories) ...[
        const SizedBox(height: 12),
        AppPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ContentHeading(story.headline, description: story.description),
              if (story.places.isNotEmpty) ...[
                const SizedBox(height: 10),
                NearbyPlaceList(story.places),
              ],
              if (story.details.isNotEmpty) ...[
                const SizedBox(height: 14),
                ContentDetailList(story.details),
              ],
            ],
          ),
        ),
      ],
      if (stories.any((story) => story.sample)) ...[
        const SizedBox(height: 14),
        const SampleNote('Örnek bilgidir; gerçek adres ve kurum değildir.'),
      ],
    ];
  }
}
