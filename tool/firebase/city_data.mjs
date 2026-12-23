// Şehir verisi: mezarlıklar ve hazır mezar kayıtları. Yeni mezar kayıtlarını
// uygulamada, vefatı bildiren yakınları ekler. Bu dosyadaki kayıtlar başlangıç içindir;
// gerçek kurulumda belediyenin kayıtlarıyla değiştirilir. Mezarlıkların adı ve
// yeri OpenStreetMap'tendir, mezar kayıtları kurgudur (soyadları "Örnek").
export const cemeteries = [
  { id: 'cebeci-asri', name: 'Cebeci Asri Mezarlığı', address: 'Gültepe Mahallesi, Altındağ', latitude: 39.94925, longitude: 32.88958 },
  { id: 'karsiyaka', name: 'Karşıyaka Mezarlığı', address: 'Karşıyaka, Yenimahalle', latitude: 39.99979, longitude: 32.78905 },
];

// Mezarlığın merkezinden north / east metre uzaktaki nokta.
export const placeIn = (cemetery, { north, east }) => ({
  latitude: cemetery.latitude + north / 111_320,
  longitude: cemetery.longitude + east / (111_320 * Math.cos((cemetery.latitude * Math.PI) / 180)),
});

const graveRecords = [
  { id: 'ornek-mezar-01', name: 'Ahmet Örnek', cemetery: 'cebeci-asri', burialDate: '2019-03-14', north: 180, east: -90 },
  { id: 'ornek-mezar-02', name: 'Ayşe Örnek', cemetery: 'cebeci-asri', burialDate: '2016-06-27', north: -140, east: 60 },
  { id: 'ornek-mezar-03', name: 'Mehmet Ali Örnek', cemetery: 'karsiyaka', burialDate: '2021-11-02', north: 320, east: -210 },
  { id: 'ornek-mezar-04', name: 'Fatma Örnek', cemetery: 'karsiyaka', burialDate: '2024-01-08', north: -260, east: 150 },
  { id: 'ornek-mezar-05', name: 'İsmail Örnek', cemetery: 'cebeci-asri', burialDate: '2009-09-19', north: 60, east: 170 },
  { id: 'ornek-mezar-06', name: 'Gülsüm Örnek', cemetery: 'karsiyaka', burialDate: '2022-05-30', north: 90, east: 280 },
  { id: 'ornek-mezar-07', name: 'Mehmet Örnek', cemetery: 'cebeci-asri', burialDate: '2013-12-11', north: -250, east: -40 },
  { id: 'ornek-mezar-08', name: 'Hatice Örnek', cemetery: 'karsiyaka', burialDate: '2025-08-23', north: -80, east: -330 },
];

// lib/core/search_text.dart içindeki searchKey ile aynı sadeleştirme.
const letters = { İ: 'i', I: 'i', ı: 'i', Ö: 'o', ö: 'o', Ü: 'u', ü: 'u', Ş: 's', ş: 's', Ç: 'c', ç: 'c', Ğ: 'g', ğ: 'g' };
export const searchKey = (text) => [...text].map((char) => letters[char] ?? char.toLowerCase()).join('').trim();

// Addaki her sözcüğün 2–15 harflik önekleri; "meh" yazınca "Mehmet" bulunur.
export const searchKeys = (name) => [...new Set(
  searchKey(name).split(/\s+/).flatMap((word) =>
    Array.from({ length: Math.max(0, Math.min(word.length, 15) - 1) }, (_, i) => word.slice(0, i + 2))),
)];

export const graves = graveRecords.map(({ north, east, cemetery: cemeteryId, burialDate, ...record }) => {
  const cemetery = cemeteries.find((item) => item.id === cemeteryId);
  return {
    ...record,
    cemeteryId,
    cemetery: cemetery.name,
    searchKeys: searchKeys(record.name),
    burialDate: new Date(`${burialDate}T12:00:00+03:00`),
    ...placeIn(cemetery, { north, east }),
  };
});
