// Firestore güvenlik kuralı testleri. Yerel öykünücüde çalışır:
//   firebase emulators:exec --only firestore "npm --prefix tool/firebase run test:rules"
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

let env;

const citizenDoc = (overrides = {}) => ({
  name: 'Ayşe Yılmaz',
  email: 'ayse@eposta.com',
  role: 'citizen',
  departmentId: null,
  active: true,
  phone: '',
  district: '',
  notificationPrefs: { requestStatus: true },
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...overrides,
});

const signedIn = (uid, email = `${uid}@eposta.com`) =>
  env.authenticatedContext(uid, { email }).firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'sehircep-app',
    firestore: { rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  // Kurallar dışında hazır belgeler: bir yönetici, bir pasif yönetici, bir vatandaş.
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'users/admin'), { name: 'Murat A.', email: 'admin@eposta.com', role: 'systemAdmin', active: true });
    await setDoc(doc(db, 'users/oldadmin'), { name: 'Eski Y.', email: 'oldadmin@eposta.com', role: 'systemAdmin', active: false });
    await setDoc(doc(db, 'users/ayse'), { name: 'Ayşe Y.', email: 'ayse@eposta.com', role: 'citizen', active: true, departmentId: null, phone: '' });
  });
});

describe('users koleksiyonu', () => {
  test('kayıt olan kişi kendi belgesini Vatandaş rolüyle açar', async () => {
    const db = signedIn('mehmet', 'mehmet@eposta.com');
    await assertSucceeds(setDoc(doc(db, 'users/mehmet'), citizenDoc({ email: 'mehmet@eposta.com' })));
  });

  test('kayıtta kendine yönetici rolü veremez', async () => {
    const db = signedIn('mehmet', 'mehmet@eposta.com');
    await assertFails(setDoc(doc(db, 'users/mehmet'), citizenDoc({ email: 'mehmet@eposta.com', role: 'systemAdmin' })));
  });

  test('başkası adına ya da farklı e-postayla belge açamaz', async () => {
    const db = signedIn('mehmet', 'mehmet@eposta.com');
    await assertFails(setDoc(doc(db, 'users/baskasi'), citizenDoc({ email: 'mehmet@eposta.com' })));
    await assertFails(setDoc(doc(db, 'users/mehmet'), citizenDoc({ email: 'baska@eposta.com' })));
  });

  test('herkes yalnızca kendi belgesini okur', async () => {
    await assertSucceeds(getDoc(doc(signedIn('ayse'), 'users/ayse')));
    await assertFails(getDoc(doc(signedIn('ayse'), 'users/admin')));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'users/ayse')));
  });

  test('aktif Sistem Yöneticisi tüm belgeleri okur, pasif yönetici okuyamaz', async () => {
    await assertSucceeds(getDoc(doc(signedIn('admin'), 'users/ayse')));
    await assertFails(getDoc(doc(signedIn('oldadmin'), 'users/ayse')));
  });

  test('kişi adını ve telefonunu değiştirir, rolünü ve aktifliğini değiştiremez', async () => {
    const db = signedIn('ayse');
    await assertSucceeds(updateDoc(doc(db, 'users/ayse'), { name: 'Ayşe Demir', phone: '0 532 123 45 67', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { role: 'systemAdmin', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { active: false, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { departmentId: 'fen-isleri', updatedAt: serverTimestamp() }));
  });

  test('Sistem Yöneticisi rol ve aktiflik değiştirir; kimse belge silemez', async () => {
    const admin = signedIn('admin');
    await assertSucceeds(updateDoc(doc(admin, 'users/ayse'), { role: 'observer', active: false }));
    await assertFails(deleteDoc(doc(admin, 'users/ayse')));
    await assertFails(deleteDoc(doc(signedIn('ayse'), 'users/ayse')));
  });

  test('kuralı yazılmamış koleksiyonlar kapalıdır', async () => {
    await assertFails(getDoc(doc(signedIn('admin'), 'reports/r1')));
  });
});
