// Örnek cenaze duyuruları. Kişiler kurgudur; kimlikleri `ornek-ilan-` ile başlar
// ve örnek bildirimlerle birlikte tek komutla silinir
// (seed_demo_reports.mjs --sil). Bazıları demo vatandaşındır; programın ve
// mezar yerinin sonradan eklenmesi onlarla denenebilir.
import { cemeteries, placeIn, searchKeys } from './city_data.mjs';

// day: tören bugüne göre kaç gün sonra; time: Türkiye saati. day yoksa program
// henüz belli değildir. north / east: mezarın mezarlık merkezine göre metresi.
export const demoNotices = [
  { id: 'ornek-ilan-01', hoursAgo: 2, name: 'Hasan Örnek', condolence: 'Lale Sokak No: 12, Bahçelievler', day: 1, time: [13, 0], prayer: 'Öğle', mosque: 'Kocatepe Camii', cemetery: 'karsiyaka' },
  { id: 'ornek-ilan-02', hoursAgo: 5, name: 'Kemal Örnek', ownerId: 'u-citizen' },
  { id: 'ornek-ilan-03', hoursAgo: 9, name: 'Zeynep Örnek', day: 1, time: [15, 30], prayer: 'İkindi', mosque: 'Hacı Bayram Camii', cemetery: 'cebeci-asri' },
  { id: 'ornek-ilan-04', hoursAgo: 40, name: 'Mustafa Örnek', ownerId: 'u-citizen', condolence: 'Gül Caddesi No: 41, Altındağ', day: -1, time: [15, 30], prayer: 'İkindi', mosque: 'Hacı Bayram Camii', cemetery: 'cebeci-asri' },
  { id: 'ornek-ilan-05', hoursAgo: 80, name: 'Emine Örnek', day: -2, time: [13, 0], prayer: 'Öğle', mosque: 'Merkez Camii', cemetery: 'karsiyaka', north: 210, east: 120 },
];

// Duyurunun ve varsa mezar kaydının belgeleri.
export function demoNoticeDocuments(demo, { now, geoPoint }) {
  const createdAt = new Date(now.getTime() - demo.hoursAgo * 3600_000);
  const cemetery = cemeteries.find((item) => item.id === demo.cemetery);
  const local = new Date(now.getTime() + 3 * 3600_000); // Türkiye UTC+3
  const ceremonyAt = cemetery
    ? new Date(Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), local.getUTCDate() + demo.day, demo.time[0] - 3, demo.time[1]))
    : null;
  const spot = demo.north === undefined ? null : placeIn(cemetery, demo);
  const location = spot && geoPoint(spot.latitude, spot.longitude);
  const place = { cemeteryId: cemetery?.id ?? null, cemetery: cemetery?.name ?? '' };
  return {
    notice: {
      ownerId: demo.ownerId ?? 'demo-vatandas',
      name: demo.name,
      ceremonyAt,
      prayer: demo.prayer ?? '',
      mosque: demo.mosque ?? '',
      ...place,
      cemeteryLocation: cemetery ? geoPoint(cemetery.latitude, cemetery.longitude) : null,
      condolence: demo.condolence ?? '',
      graveLocation: location,
      listedAt: ceremonyAt ?? createdAt,
      createdAt,
      updatedAt: createdAt,
    },
    grave: location && {
      name: demo.name,
      ...place,
      location,
      burialDate: ceremonyAt,
      searchKeys: searchKeys(demo.name),
    },
  };
}
