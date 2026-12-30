// P-15.5 – Ulaşım Kartım

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/widgets/empty_image_box.dart';

/// Ulaşım kartının görünümü: numarasının sonu ve bakiyesi.
class TransitCardVisual extends StatelessWidget {
  const TransitCardVisual({
    super.key,
    required this.number,
    required this.balanceLabel,
  });

  /// "•••• 1234" biçiminde.
  final String number;
  final String balanceLabel;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight:
          170 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
    ),
    child: AspectRatio(
      // Increase vertical space when system text size is enlarged.
      aspectRatio:
          1.7 / MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/transit_card_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const EmptyImageBox(
                color: AppBrand.primaryDark,
                iconColor: Colors.white38,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.directions_bus_filled_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ulaşım Kartım',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            _DemoBadge(),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.contactless_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    number,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(height: 1, width: 175, color: Colors.white38),
                  const SizedBox(height: 4),
                  const Text(
                    'Bakiye',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  Text(
                    balanceLabel,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFADE5D5),
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Text(
      'Deneme kartı',
      style: TextStyle(
        color: Color(0xFF07554C),
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
