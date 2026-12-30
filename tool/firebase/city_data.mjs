// P-5.3 – Mezarlıklar, duraklar, hatlar

// Şehir verisi: mezarlıklar, hazır mezar kayıtları, duraklar ve hatlar. Yeni
// mezar kayıtlarını uygulamada, vefatı bildiren yakınları ekler. Bu dosyadaki
// kayıtlar başlangıç içindir; gerçek kurulumda belediyenin kayıtlarıyla
// değiştirilir. Mezarlıkların ve durakların adı ile yeri OpenStreetMap'tendir;
// mezar kayıtları (soyadları "Örnek"), hatlar ve sefer saatleri kurgudur.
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

export const transitStops = [
  { id: 'akkopru', name: 'Akköprü', latitude: 39.95159, longitude: 32.83417 },
  { id: 'asti', name: 'AŞTİ', latitude: 39.91825, longitude: 32.81437 },
  { id: 'bahcelievler', name: 'Bahçelievler', latitude: 39.93113, longitude: 32.81996 },
  { id: 'besevler', name: 'Beşevler', latitude: 39.93265, longitude: 32.82888 },
  { id: 'bilkent', name: 'Bilkent', latitude: 39.90755, longitude: 32.7654 },
  { id: 'demirtepe', name: 'Demirtepe', latitude: 39.92572, longitude: 32.84769 },
  { id: 'dikimevi', name: 'Dikimevi', latitude: 39.93259, longitude: 32.87802 },
  { id: 'etlik-sehir-hastanesi', name: 'Etlik Şehir Hastanesi', latitude: 39.96153, longitude: 32.82914 },
  { id: 'kizilay', name: 'Kızılay', latitude: 39.92054, longitude: 32.85395 },
  { id: 'kolej', name: 'Kolej', latitude: 39.92342, longitude: 32.86144 },
  { id: 'kugulu-park', name: 'Kuğulu Park', latitude: 39.90181, longitude: 32.85983 },
  { id: 'kurtulus', name: 'Kurtuluş', latitude: 39.92831, longitude: 32.86844 },
  { id: 'milli-kutuphane', name: 'Millî Kütüphane', latitude: 39.91523, longitude: 32.82722 },
  { id: 'necatibey', name: 'Necatibey', latitude: 39.9151, longitude: 32.84439 },
  { id: 'sihhiye', name: 'Sıhhiye', latitude: 39.92816, longitude: 32.85508 },
  { id: 'sogutozu', name: 'Söğütözü', latitude: 39.91064, longitude: 32.80812 },
  { id: 'ulus', name: 'Ulus', latitude: 39.93922, longitude: 32.85067 },
  { id: 'yenimahalle', name: 'Yenimahalle', latitude: 39.96191, longitude: 32.80454 },
];

// Duraklar [kimlik, kalkıştan sonraki dakika] çiftidir; ilk ve son sefer
// "saat.dakika" yazılır. Dönüşte aynı duraklar ters sırayla geçilir.
const minutesOf = (clock) => clock.split('.').reduce((hours, minutes) => Number(hours) * 60 + Number(minutes));
export const transitLines = [
  { number: '101', name: 'Ulus – Bahçelievler', first: '06.30', last: '23.00', headwayMinutes: 15,
    stops: [['ulus', 0], ['sihhiye', 5], ['kizilay', 9], ['demirtepe', 12], ['besevler', 17], ['bahcelievler', 20]] },
  { number: '102', name: 'Kızılay – Bilkent', first: '06.45', last: '22.45', headwayMinutes: 20,
    stops: [['kizilay', 0], ['necatibey', 3], ['milli-kutuphane', 7], ['sogutozu', 12], ['bilkent', 21]] },
  { number: '103', name: 'Dikimevi – AŞTİ', first: '06.00', last: '23.30', headwayMinutes: 10,
    stops: [['dikimevi', 0], ['kurtulus', 4], ['kolej', 7], ['kizilay', 10], ['demirtepe', 13], ['besevler', 18], ['asti', 25]] },
  { number: '104', name: 'Kuğulu Park – Etlik Şehir Hastanesi', first: '07.00', last: '22.00', headwayMinutes: 30,
    stops: [['kugulu-park', 0], ['kizilay', 7], ['sihhiye', 10], ['ulus', 15], ['akkopru', 21], ['etlik-sehir-hastanesi', 26]] },
  { number: '105', name: 'Ulus – Yenimahalle', first: '06.15', last: '23.15', headwayMinutes: 12,
    stops: [['ulus', 0], ['akkopru', 7], ['yenimahalle', 15]] },
].map(({ first, last, stops, ...line }) => ({
  id: line.number,
  ...line,
  firstDeparture: minutesOf(first),
  lastDeparture: minutesOf(last),
  stops: stops.map(([stopId, minutes]) => ({ stopId, minutes })),
}));
