import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';

/// Haritadan seçilen yer ve bulunabildiyse adresi.
typedef PickedPlace = ({LatLng point, String? address});

/// Sorunun yerini haritada seçme ekranı. İğne ortada sabit durur, kullanıcı
/// haritayı altında kaydırır.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  /// Haritanın açıldığı yer; verilmezse şehir merkezi.
  final LatLng? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  late LatLng _point = widget.initial ?? AppBrand.mapCenter;
  String? _address;
  bool _searching = false;
  bool _locating = false;
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    _lookUp();
  }

  @override
  void dispose() {
    _settle?.cancel();
    _map.dispose();
    super.dispose();
  }

  void _moved(LatLng point) {
    _point = point;
    // Adres, harita kaydırılırken değil durunca aranır.
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 500), _lookUp);
  }

  Future<void> _lookUp() async {
    final point = _point;
    setState(() => _searching = true);
    final address = await LocationService.instance.addressOf(point);
    if (!mounted || point != _point) return;
    setState(() {
      _address = address;
      _searching = false;
    });
  }

  Future<void> _goToUser() async {
    setState(() => _locating = true);
    try {
      final point = await LocationService.instance.current();
      if (!mounted) return;
      _map.move(point, 17);
      _point = point;
      unawaited(_lookUp());
    } on AppFailure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar('Konumu Seçin'),
    body: Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: CityMap(
                  controller: _map,
                  center: _point,
                  zoom: 17,
                  onMoved: _moved,
                ),
              ),
              // İğnenin ucu haritanın tam ortasını gösterir.
              const Center(
                child: IgnorePointer(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 44),
                    child: SizedBox(
                      width: 48,
                      height: 44,
                      child: MapPin(color: Color(0xFFC44843), size: 42),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: MapRoundButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Konumuma git',
                  busy: _locating,
                  onPressed: _goToUser,
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const TintedIcon(Icons.location_on_outlined, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _searching
                            ? 'Adres aranıyor…'
                            : _address ?? 'İğneyi sorunun olduğu yere getirin.',
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pop<PickedPlace>((point: _point, address: _address)),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppBrand.primaryDark,
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Bu Konumu Kullan'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
