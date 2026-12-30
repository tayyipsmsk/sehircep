// P-1.5 – Ortak yardımcılar

/// "240 m", bir kilometreden sonra "1,2 km".
String distanceLabel(double meters) => meters < 1000
    ? '${meters.round()} m'
    : '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
