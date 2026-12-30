// Örnek arıza bildirimlerini işlem geçmişleriyle, örnek cenaze duyurularını mezar
// kayıtlarıyla, demo vatandaşın ulaşım kartını hareketleriyle, ana sayfaya örnek
// su kesintisini ve örnek acil toplanma yerini yazar. `--sil` verilirse yalnızca bu örnekleri kaldırır. Vatandaşların gerçek
// kayıtlarına dokunmaz.
//
// Yerel öykünücüde:
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8085 npm --prefix tool/firebase run seed:reports
// Canlı projede (yönetici anahtarı proje klasörünün dışında durur):
//   GOOGLE_APPLICATION_CREDENTIALS=/yol/anahtar.json npm --prefix tool/firebase run seed:reports
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, GeoPoint } from 'firebase-admin/firestore';

import { reportCategories } from './base_data.mjs';
import { demoCardDocuments, demoCardId } from './demo_card.mjs';
import { demoNoticeDocuments, demoNotices } from './demo_notices.mjs';
import { demoReportDocuments, demoReports } from './demo_reports.mjs';
import { demoStoryDocuments } from './demo_stories.mjs';

const projectId = 'sehircep-app';
const usingEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
initializeApp(usingEmulator ? { projectId } : { projectId, credential: applicationDefault() });
const db = getFirestore();
const remove = process.argv.includes('--sil');

const now = new Date();
const batch = db.batch();
const geoPoint = (latitude, longitude) => new GeoPoint(latitude, longitude);

// Örnek bildirimde sonradan yapılan işlemler, destekler ve bildirimler de
// silinir.
const relatedTo = [
  ['ticket_activities', 'ticketId'],
  ['notifications', 'reportId'],
  ['report_supports', 'reportId'],
  ['report_photos', 'reportId'],
];

for (const demo of demoReports) {
  if (remove) {
    batch.delete(db.doc(`reports/${demo.id}`));
    for (const [name, field] of relatedTo) {
      const related = await db.collection(name).where(field, '==', demo.id).select().get();
      related.docs.forEach((doc) => batch.delete(doc.ref));
    }
    continue;
  }
  const category = reportCategories.find((item) => item.id === demo.category);
  const { report, activities } = demoReportDocuments(demo, category, { now, geoPoint });
  batch.set(db.doc(`reports/${demo.id}`), report);
  for (const { id, ...activity } of activities) batch.set(db.doc(`ticket_activities/${id}`), activity);
}
for (const demo of demoNotices) {
  const { notice, grave } = demoNoticeDocuments(demo, { now, geoPoint });
  // Denerken eklenmiş mezar yeri de temizlenir.
  batch.delete(db.doc(`graves/${demo.id}`));
  if (remove) {
    batch.delete(db.doc(`death_notices/${demo.id}`));
    continue;
  }
  batch.set(db.doc(`death_notices/${demo.id}`), notice);
  if (grave) batch.set(db.doc(`graves/${demo.id}`), grave);
}
// Denerken eklenmiş kart hareketleri de temizlenir.
const cardHistory = await db.collection('card_transactions').where('cardId', '==', demoCardId).select().get();
cardHistory.docs.forEach((doc) => batch.delete(doc.ref));
if (remove) {
  batch.delete(db.doc(`transit_cards/${demoCardId}`));
} else {
  const { card, transactions } = demoCardDocuments({ now });
  batch.set(db.doc(`transit_cards/${demoCardId}`), card);
  for (const { id, ...transaction } of transactions) batch.set(db.doc(`card_transactions/${id}`), transaction);
}
for (const { id, ...story } of demoStoryDocuments({ now, geoPoint })) {
  const ref = db.doc(`city_stories/${id}`);
  if (remove) batch.delete(ref);
  else batch.set(ref, story);
}
await batch.commit();
console.log(`${demoReports.length} örnek bildirim ve ${demoNotices.length} örnek cenaze duyurusu ve demo ulaşım kartı ${remove ? 'silindi' : 'yazıldı'}${usingEmulator ? ' (öykünücü)' : ''}.`);
