// P-9.3 – Konum seçme ekranı

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';

/// Haritadan seçilen yer ve bulunabildiyse adresi.
typedef PickedPlace = ({LatLng point, String? address});

/// Haritada yer seçme ekranı: arızanın yeri ya da mezar yeri. İğne ortada
/// sabit durur, kullanıcı haritayı altında kaydırır.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({
    super.key,
    this.initial,
    this.title = 'Konumu Seçin',
    this.hint = 'İğneyi sorunun olduğu yere getirin.',
    this.action = 'Bu Konumu Kullan',
    this.zoom = 17,
    this.showAddress = true,
    this.check,
  });

  /// Haritanın açıldığı yer; verilmezse şehir merkezi.
  final LatLng? initial;
  final String title;

  /// Adres bulunana kadar gösterilen açıklama.
  final String hint;

  /// Seçimi tamamlayan düğmenin adı.
  final String action;
  final double zoom;

  /// `false` ise adres aranmaz, hep [hint] görünür.
  final bool showAddress;

  /// Seçilen yer uygun değilse nedenini döner; ekran açık kalır.
  final String? Function(LatLng point)? check;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  late LatLng _point = widget.initial ?? AppBrand.mapCenter;
  String? _address;

  /// Seçilen yerin neden uygun olmadığı; harita kaydırılınca silinir.
  String? _problem;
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
    if (_problem != null) setState(() => _problem = null);
    // Adres, harita kaydırılırken değil durunca aranır.
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 500), _lookUp);
  }

  Future<void> _lookUp() async {
    if (!widget.showAddress) return;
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
    setState(() {
      _locating = true;
      _problem = null;
    });
    try {
      final point = await LocationService.instance.current();
      if (!mounted) return;
      _map.move(point, widget.zoom);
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

  void _confirm() {
    final problem = widget.check?.call(_point);
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    Navigator.of(context)
        .pop<PickedPlace>((point: _point, address: _address));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(widget.title),
    body: Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: CityMap(
                  controller: _map,
                  center: _point,
                  zoom: widget.zoom,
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
                        _problem ??
                            (_searching
                                ? 'Adres aranıyor…'
                                : _address ?? widget.hint),
                        style: TextStyle(
                          color: _problem == null
                              ? AppBrand.ink
                              : const Color(0xFFB3261E),
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _confirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppBrand.primaryDark,
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(widget.action),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
