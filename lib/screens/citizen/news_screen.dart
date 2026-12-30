// P-7.4 – Haberler

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/citizen/news_detail_screen.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Ana sayfadaki haber bölümünün ve haber listesinin adı.
const newsTitle = 'Şehirdeki Gelişmeler';

/// Şehrin olumlu gelişmeleri ve etkinlikleri; konuya göre süzülür.
/// Giriş yapmadan görülebilir.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final _news = LiveData(CityContentRepository.instance.watchNews);
  NewsCategory? _category;

  @override
  void dispose() {
    _news.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(newsTitle),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListenableBuilder(
            listenable: _news,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: _content(),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content() {
    final all = _news.value;
    if (all == null) {
      return [
        if (_news.error case final message?)
          ErrorRetryView(message: message, onRetry: _news.retry)
        else
          const LoadingView(message: 'Haberler yükleniyor…'),
      ];
    }
    if (all.isEmpty) {
      return const [
        EmptyStateView(
          icon: Icons.newspaper_outlined,
          title: 'Henüz haber yok',
          message: 'Şehrin gelişmeleri ve etkinlikleri burada yayımlanacak.',
        ),
      ];
    }
    // Yalnızca haberi olan konular süzgeçte görünür.
    final categories = [
      for (final category in NewsCategory.values)
        if (all.any((news) => news.category == category)) category,
    ];
    final selected = categories.contains(_category) ? _category : null;
    return [
      if (_news.error case final message?)
        ErrorBanner(message: message, onRetry: _news.retry),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final category in [null, ...categories])
            AppChoiceChip(
              label: category?.label ?? 'Tümü',
              selected: selected == category,
              onSelected: () => setState(() => _category = category),
            ),
        ],
      ),
      const SizedBox(height: 14),
      for (final news in all)
        if (selected == null || news.category == selected)
          _NewsCard(news, key: ValueKey(news.id)),
      if (all.any((news) => news.sample)) ...[
        const SizedBox(height: 4),
        const SampleNote('Örnek haberler gösterilmektedir.'),
      ],
    ];
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard(this.news, {super.key});

  final NewsItem news;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: AppBrand.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppBrand.cardBorder),
      ),
      child: InkWell(
        onTap: () => openNews(context, news),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox.square(
                  dimension: 84,
                  child: NewsImage(news, iconSize: 30),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ContentTag(news.category.label),
                        Text(
                          nearDay(news.publishedAt, DateTime.now()),
                          style: const TextStyle(
                            color: AppBrand.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      news.title,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    if (news.summary.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        news.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 12.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
