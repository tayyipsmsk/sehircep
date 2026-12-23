import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/funeral_plan.dart';
import 'package:sehircep/services/phone_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';

/// Cenaze ekranlarında ortak kullanılan parçalar.
const funeralTeal = AppBrand.primaryDark;

/// Telefonun arama ekranını açar; açılamazsa numarayı gösterir.
Future<void> callPhone(
  BuildContext context,
  String number, {
  required String name,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await PhoneService.instance.dial(number)) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('Arama ekranı açılamadı. $name: $number')),
    );
}

Future<void> callFuneralHotline(BuildContext context) => callPhone(
  context,
  AppBrand.funeralHotline,
  name: 'Cenaze Hizmetleri Hattı',
);

/// Cenaze kartlarındaki ince çerçeveli düğme (yol tarifi, paylaşma, harita).
class FuneralOutlinedButton extends StatelessWidget {
  const FuneralOutlinedButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = funeralTeal,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: color,
      side: const BorderSide(color: AppBrand.cardBorder),
      minimumSize: const Size(0, 44),
      shape: const StadiumBorder(),
    ),
    icon: Icon(icon, size: 18),
    label: FittedBox(child: Text(label)),
  );
}

/// Yalnızca telefonla verilen hizmetler ve hattı arama düğmesi.
class FuneralHotlineCard extends StatelessWidget {
  const FuneralHotlineCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    decoration: BoxDecoration(
      color: funeralTeal,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cenaze Hizmetleri Hattı',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Nakil aracı, taziye çadırı, masa ve sandalye için arayın.',
                style: TextStyle(
                  color: Color(0xDDFFFFFF),
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: () => callFuneralHotline(context),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: funeralTeal,
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.call, size: 18),
          label: const Text(
            AppBrand.funeralHotline,
            semanticsLabel: 'Hattı ara: ${AppBrand.funeralHotline}',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

/// Başlıktaki düğme kendi boşluğunu getirir; üstte ayrıca boşluk bırakılmaz.
EdgeInsets _panelPadding({required bool editable}) =>
    EdgeInsets.fromLTRB(14, editable ? 4 : 14, 14, 12);

/// Cenaze programı: gün ve saat, namaz, defin yeri ve mezarlığın haritadaki
/// konumu.
class FuneralPlanPanel extends StatelessWidget {
  const FuneralPlanPanel({
    super.key,
    required this.plan,
    this.onEdit,
    this.showMap = true,
  });

  final FuneralPlan plan;

  /// Verilirse başlığın yanında "Düzenle" düğmesi görünür.
  final VoidCallback? onEdit;
  final bool showMap;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: _panelPadding(editable: onEdit != null),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FuneralPanelTitle(
          'Cenaze Programı',
          action: 'Düzenle',
          onAction: onEdit,
        ),
        SizedBox(height: onEdit == null ? 6 : 0),
        InfoRow(
          icon: Icons.schedule_rounded,
          label: 'Gün ve saat',
          value: dateAndTime(plan.at),
        ),
        InfoRow(
          icon: Icons.mosque_outlined,
          label: 'Cenaze namazı',
          value: plan.prayerText,
        ),
        InfoRow(
          icon: Icons.landscape_outlined,
          label: 'Defin yeri',
          value: plan.cemetery.name,
        ),
        if (showMap)
          _PlaceMap(
            point: plan.cemetery.location,
            action: 'Mezarlığa Yol Tarifi',
          ),
      ],
    ),
  );
}

/// Mezarın haritada işaretlenen yeri ve yol tarifi.
class GravePlacePanel extends StatelessWidget {
  const GravePlacePanel({
    super.key,
    required this.location,
    required this.cemetery,
    required this.onEdit,
  });

  final LatLng location;
  final Cemetery cemetery;

  /// Yanlış işaretlenen yeri düzeltme.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: _panelPadding(editable: onEdit != null),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FuneralPanelTitle('Mezar Yeri', action: 'Düzelt', onAction: onEdit),
        SizedBox(height: onEdit == null ? 6 : 0),
        InfoRow(
          icon: Icons.landscape_outlined,
          label: 'Mezarlık',
          value: cemetery.name,
        ),
        _PlaceMap(point: location, action: 'Mezara Yol Tarifi'),
      ],
    ),
  );
}

/// Panel başlığı; [onAction] verilirse sağında küçük bir düğme bulunur.
class FuneralPanelTitle extends StatelessWidget {
  const FuneralPanelTitle(
    this.text, {
    super.key,
    this.action = '',
    this.onAction,
  });

  final String text;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (onAction != null)
        TextButton.icon(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: funeralTeal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          icon: const Icon(Icons.edit_outlined, size: 17),
          label: Text(action),
        ),
    ],
  );
}

class _PlaceMap extends StatelessWidget {
  const _PlaceMap({required this.point, required this.action});

  final LatLng point;
  final String action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MapPreview(point: point, height: 140),
        const SizedBox(height: 10),
        FuneralOutlinedButton(
          icon: Icons.directions_outlined,
          label: action,
          onPressed: () => openDirections(context, point),
        ),
      ],
    ),
  );
}
