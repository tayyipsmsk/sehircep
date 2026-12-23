// Başlangıç verisini yazar: birimler (`departments`), rol yetkileri (`roles`),
// arıza kategorileri (`report_categories`), mezarlıklar (`cemeteries`), mezar
// kayıtları (`graves`) ve demo hesaplar (Authentication + `users`). Tekrar
// çalıştırılabilir: hesaplar dışındaki var olan belgelere dokunulmaz
// (yöneticinin değişiklikleri korunur); demo hesabın şifresi, adı, rolü ve
// birimi demo değerlerine döner, telefon, mahalle ve bildirim tercihleri
// korunur.
//
// Yerel öykünücüde:
//   firebase emulators:exec --only auth,firestore "npm --prefix tool/firebase run seed"
// Canlı projede (yönetici anahtarı proje klasörünün dışında durur):
//   GOOGLE_APPLICATION_CREDENTIALS=/yol/anahtar.json npm --prefix tool/firebase run seed
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue, GeoPoint } from 'firebase-admin/firestore';

import { departments, reportCategories, rolePermissions } from './base_data.mjs';
import { cemeteries, graves } from './city_data.mjs';
import { demoPassword, demoUsers } from './demo_users.mjs';

const projectId = 'sehircep-app';
const usingEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
initializeApp(usingEmulator ? { projectId } : { projectId, credential: applicationDefault() });

const auth = getAuth();
const db = getFirestore();

// Yalnızca eksik belgeyi yazar; var olana dokunmaz.
async function createIfMissing(path, data) {
  try {
    await db.doc(path).create(data);
    return true;
  } catch (error) {
    if (error.code === 6) return false; // ALREADY_EXISTS
    throw error;
  }
}

for (const { id, name, order } of departments) {
  const added = await createIfMissing(`departments/${id}`, { name, order, createdAt: FieldValue.serverTimestamp() });
  console.log(`${added ? '✓' : '·'} birim ${name}`);
}
for (const [role, permissions] of Object.entries(rolePermissions)) {
  const added = await createIfMissing(`roles/${role}`, { permissions, updatedAt: FieldValue.serverTimestamp() });
  console.log(`${added ? '✓' : '·'} rol ${role}`);
}
for (const { id, ...category } of reportCategories) {
  const added = await createIfMissing(`report_categories/${id}`, category);
  console.log(`${added ? '✓' : '·'} kategori ${category.name}`);
}
for (const [collection, label, places] of [['cemeteries', 'mezarlık', cemeteries], ['graves', 'mezar kaydı', graves]]) {
  for (const { id, latitude, longitude, ...place } of places) {
    const added = await createIfMissing(`${collection}/${id}`, { ...place, location: new GeoPoint(latitude, longitude) });
    console.log(`${added ? '✓' : '·'} ${label} ${place.name}`);
  }
}

for (const user of demoUsers) {
  const account = { email: user.email, password: demoPassword, displayName: user.name };
  try {
    await auth.updateUser(user.uid, account);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
    await auth.createUser({ uid: user.uid, ...account });
  }

  const ref = db.collection('users').doc(user.uid);
  const existing = await ref.get();
  await ref.set(
    {
      name: user.name,
      email: user.email,
      role: user.role,
      departmentId: user.departmentId,
      active: true,
      ...(existing.exists
        ? {}
        : {
            phone: '',
            district: '',
            notificationPrefs: { requestStatus: true, announcements: true, events: false, nearby: true },
            createdAt: FieldValue.serverTimestamp(),
          }),
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  console.log(`✓ ${user.email} (${user.role})`);
}
console.log(`${demoUsers.length} demo hesap hazır${usingEmulator ? ' (öykünücü)' : ''}.`);
