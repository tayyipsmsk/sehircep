// Firestore güvenlik kuralı testleri. Yerel öykünücüde çalışır:
//   firebase emulators:exec --only firestore "npm --prefix tool/firebase run test:rules"
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, getDocs, collection, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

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
  // Kurallar dışında hazır belgeler: yöneticiler, bir birim yöneticisi, bir
  // vatandaş, bir birim ve bir rol.
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const user = (name, email, role, extra = {}) => ({
      name, email, role, departmentId: null, active: true, phone: '', district: '',
      notificationPrefs: {}, createdAt: new Date(0), updatedAt: new Date(0), ...extra,
    });
    await setDoc(doc(db, 'users/admin'), user('Murat A.', 'admin@eposta.com', 'systemAdmin'));
    await setDoc(doc(db, 'users/oldadmin'), user('Eski Y.', 'oldadmin@eposta.com', 'systemAdmin', { active: false }));
    await setDoc(doc(db, 'users/zeynep'), user('Zeynep D.', 'zeynep@eposta.com', 'unitManager', { departmentId: 'fen-isleri' }));
    await setDoc(doc(db, 'users/ayse'), user('Ayşe Y.', 'ayse@eposta.com', 'citizen'));
    await setDoc(doc(db, 'departments/fen-isleri'), { name: 'Fen İşleri', order: 1, createdAt: new Date(0) });
    await setDoc(doc(db, 'roles/unitManager'), { permissions: ['viewDepartmentTickets'], updatedAt: new Date(0) });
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
    await assertSucceeds(updateDoc(doc(admin, 'users/ayse'), { role: 'observer', active: false, updatedAt: serverTimestamp() }));
    await assertFails(deleteDoc(doc(admin, 'users/ayse')));
    await assertFails(deleteDoc(doc(signedIn('ayse'), 'users/ayse')));
  });

  test('yönetici personeli var olan bir birime bağlar', async () => {
    const admin = signedIn('admin');
    await assertSucceeds(updateDoc(doc(admin, 'users/ayse'), { role: 'fieldTeam', departmentId: 'fen-isleri', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/zeynep'), { departmentId: 'olmayan-birim', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/zeynep'), { departmentId: null, updatedAt: serverTimestamp() }));
  });

  test('yönetici giriş adresini, kendi rolünü ve aktifliğini değiştiremez', async () => {
    const admin = signedIn('admin');
    await assertFails(updateDoc(doc(admin, 'users/ayse'), { email: 'baska@eposta.com', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/admin'), { role: 'observer', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/admin'), { active: false, updatedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(doc(admin, 'users/admin'), { name: 'Murat Aydın', updatedAt: serverTimestamp() }));
  });

  test('yeni personelin belgesini yalnızca aktif yönetici yazar', async () => {
    const staff = (extra = {}) => citizenDoc({ name: 'Deniz A.', email: 'deniz@eposta.com', role: 'fieldTeam', departmentId: 'fen-isleri', ...extra });
    await assertSucceeds(setDoc(doc(signedIn('admin'), 'users/deniz'), staff()));
    await assertFails(setDoc(doc(signedIn('admin'), 'users/deniz2'), staff({ departmentId: null })));
    await assertFails(setDoc(doc(signedIn('oldadmin'), 'users/deniz3'), staff()));
    await assertFails(setDoc(doc(signedIn('zeynep'), 'users/deniz4'), staff()));
  });

  test('birim yöneticisi başka kullanıcıyı okuyamaz ve değiştiremez', async () => {
    const db = signedIn('zeynep');
    await assertFails(getDoc(doc(db, 'users/ayse')));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { active: false, updatedAt: serverTimestamp() }));
  });

  test('kuralı yazılmamış koleksiyonlar kapalıdır', async () => {
    await assertFails(getDoc(doc(signedIn('admin'), 'reports/r1')));
  });
});

describe('departments koleksiyonu', () => {
  const department = (extra = {}) => ({ name: 'Zabıta', order: 8, createdAt: serverTimestamp(), ...extra });

  test('oturum açmış herkes birimleri okur, misafir okuyamaz', async () => {
    await assertSucceeds(getDocs(collection(signedIn('ayse'), 'departments')));
    await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'departments')));
  });

  test('birimi yalnızca aktif yönetici ekler ve siler, kimse adını değiştiremez', async () => {
    await assertSucceeds(setDoc(doc(signedIn('admin'), 'departments/zabita'), department()));
    await assertFails(setDoc(doc(signedIn('admin'), 'departments/x'), department({ extra: true })));
    await assertFails(setDoc(doc(signedIn('zeynep'), 'departments/imar'), department({ name: 'İmar' })));
    await assertFails(updateDoc(doc(signedIn('admin'), 'departments/fen-isleri'), { name: 'Yeni Ad' }));
    await assertFails(deleteDoc(doc(signedIn('zeynep'), 'departments/fen-isleri')));
    await assertSucceeds(deleteDoc(doc(signedIn('admin'), 'departments/fen-isleri')));
  });
});

describe('roles koleksiyonu', () => {
  const role = (permissions) => ({ permissions, updatedAt: serverTimestamp() });

  test('oturum açmış herkes rolleri okur', async () => {
    await assertSucceeds(getDoc(doc(signedIn('ayse'), 'roles/unitManager')));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'roles/unitManager')));
  });

  test('yönetici yetkileri değiştirir; Sistem Yöneticisi rolü kilitlidir', async () => {
    const admin = signedIn('admin');
    await assertSucceeds(setDoc(doc(admin, 'roles/unitManager'), role(['viewDepartmentTickets', 'viewAllTickets'])));
    await assertFails(setDoc(doc(admin, 'roles/unitManager'), role(['herSeyiYap'])));
    await assertFails(setDoc(doc(admin, 'roles/systemAdmin'), role([])));
    await assertFails(setDoc(doc(admin, 'roles/yeniRol'), role([])));
    await assertFails(deleteDoc(doc(admin, 'roles/unitManager')));
  });

  test('yönetici olmayan rol yetkilerini değiştiremez', async () => {
    await assertFails(setDoc(doc(signedIn('zeynep'), 'roles/unitManager'), role(['viewAllTickets'])));
    await assertFails(setDoc(doc(signedIn('oldadmin'), 'roles/unitManager'), role(['viewAllTickets'])));
  });
});
