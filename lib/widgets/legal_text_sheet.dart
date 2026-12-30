// P-6.7 – Vatandaş kaydı

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';

/// Kayıt ve Gizlilik ekranlarında gösterilen yasal metinler.
enum LegalText {
  kvkk('KVKK Aydınlatma Metni', [
    'Bu metin, 6698 sayılı Kişisel Verilerin Korunması Kanunu kapsamında, '
        'ŞehirCep uygulamasını kullanan vatandaşların kişisel verilerinin '
        'işlenmesine ilişkin bilgilendirme amacıyla hazırlanmıştır.',
    'İşlenen veriler: ad soyad, e-posta adresi, telefon numarası, bildirim '
        'sırasında paylaştığınız fotoğraf ve konum bilgileri, eklerseniz '
        'yalnızca sizin gördüğünüz profil fotoğrafınız.',
    'İşleme amacı: başvurularınızın ilgili belediye birimine iletilmesi, '
        'sürecin takibi ve size bilgilendirme yapılmasıdır. Verileriniz bu '
        'amaçlar dışında kullanılmaz ve üçüncü kişilerle paylaşılmaz.',
    'Kanun’un 11. maddesi kapsamındaki haklarınızı kullanmak için '
        'belediyenin iletişim kanallarından başvurabilirsiniz.',
  ]),
  terms('Kullanım Koşulları', [
    'ŞehirCep, belediye hizmetlerine ilişkin bildirim ve taleplerin '
        'iletilmesi için sunulan bir uygulamadır.',
    'Bildirimlerde gerçeğe aykırı, yanıltıcı veya başkalarının haklarını '
        'ihlal eden içerik paylaşılmamalıdır. Bu tür bildirimler kapatılabilir '
        've hesap askıya alınabilir.',
    'Bildirimlere eklediğiniz fotoğraflarda kişilerin yüzleri ve araç '
        'plakaları gibi kişisel bilgilerin görünmemesine özen gösterin.',
    'Acil durumlarda uygulama yerine 112 Acil Çağrı Merkezi’ni arayın.',
  ]);

  const LegalText(this.title, this.paragraphs);
  final String title;
  final List<String> paragraphs;
}

/// Yasal metni alttan açılan, kaydırılabilir bir pencerede gösterir.
void showLegalTextSheet(BuildContext context, LegalText text) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .62,
        maxChildSize: .92,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          children: [
            Text(
              text.title,
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            for (final paragraph in text.paragraphs) ...[
              Text(
                paragraph,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(backgroundColor: AppBrand.primary),
              child: const Text('Anladım'),
            ),
          ],
        ),
      ),
    );
