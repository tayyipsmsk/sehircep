// Örnek arıza bildirimlerini ve işlem geçmişlerini yazar; `--sil` verilirse
// `demo-` ile başlayan örnekleri kaldırır. Vatandaşların gerçek
// bildirimlerine dokunmaz.
//
// Yerel öykünücüde:
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8085 npm --prefix tool/firebase run seed:reports
// Canlı projede (yönetici anahtarı proje klasörünün dışında durur):
//   GOOGLE_APPLICATION_CREDENTIALS=/yol/anahtar.json npm --prefix tool/firebase run seed:reports
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, GeoPoint } from 'firebase-admin/firestore';

import { reportCategories } from './base_data.mjs';
import { demoReportDocuments, demoReports } from './demo_reports.mjs';

const projectId = 'sehircep-app';
const usingEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
initializeApp(usingEmulator ? { projectId } : { projectId, credential: applicationDefault() });
const db = getFirestore();
const remove = process.argv.includes('--sil');

const now = new Date();
const batch = db.batch();
for (const demo of demoReports) {
  const category = reportCategories.find((item) => item.id === demo.category);
  const { report, activities } = demoReportDocuments(demo, category, {
    now,
    geoPoint: (latitude, longitude) => new GeoPoint(latitude, longitude),
  });
  if (!remove) {
    batch.set(db.doc(`reports/${demo.id}`), report);
    for (const { id, ...activity } of activities) batch.set(db.doc(`ticket_activities/${id}`), activity);
    continue;
  }
  batch.delete(db.doc(`reports/${demo.id}`));
  // Örnek bildirimde sonradan yapılan işlemler ve verilen destekler de silinir.
  for (const [name, field] of [['ticket_activities', 'ticketId'], ['report_supports', 'reportId'], ['report_photos', 'reportId'], ['notifications', 'reportId']]) {
    const related = await db.collection(name).where(field, '==', demo.id).select().get();
    related.docs.forEach((doc) => batch.delete(doc.ref));
  }
}
await batch.commit();
console.log(`${demoReports.length} örnek bildirim ${remove ? 'silindi' : 'yazıldı'}${usingEmulator ? ' (öykünücü)' : ''}.`);
