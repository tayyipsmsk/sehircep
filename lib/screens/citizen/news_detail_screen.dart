// P-7.4 – Haberler

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_content.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

void openNews(BuildContext context, NewsItem news) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => NewsDetailScreen(news)));

/// Haberin tamamı: görsel, tarih, bilgi satırları ve metin.
class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen(this.news, {super.key});

  final NewsItem news;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar('Haber Detayı'),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(height: 200, child: NewsImage(news)),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ContentTag(news.category.label),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fullDate(news.publishedAt),
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                news.title,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              if (news.summary.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  news.summary,
                  style: const TextStyle(
                    color: AppBrand.muted,
                    fontSize: 14.5,
                    height: 1.4,
                  ),
                ),
              ],
              if (news.details.isNotEmpty) ...[
                const SizedBox(height: 16),
                ContentDetailList(news.details, onCard: false),
              ],
              ContentParagraphs(news.body),
              if (news.sample) ...[
                const SizedBox(height: 18),
                const SampleNote('Örnek haberdir; yer ve tarihler kurgudur.'),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
