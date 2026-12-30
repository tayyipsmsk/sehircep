// P-4.7 – Kural testleri

// Firestore güvenlik kuralı testleri. Yerel öykünücüde çalışır:
//   firebase emulators:exec --only firestore "npm --prefix tool/firebase run test:rules"
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes, GeoPoint, collection, deleteDoc, doc, getDoc, getDocs, increment, limit, orderBy, query,
  serverTimestamp, setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore';

import { reportCategories, rolePermissions } from './base_data.mjs';
import { cemeteries, graves, transitLines, transitStops } from './city_data.mjs';
import { dutyRosters, helpArticles, news, pharmacies } from './content_data.mjs';
import { cityPlaces } from './place_data.mjs';
import { demoStoryDocuments } from './demo_stories.mjs';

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
    await setDoc(doc(db, 'users/hakan'), user('Hakan Y.', 'hakan@eposta.com', 'unitManager', { departmentId: 'elektrik-aydinlatma' }));
    await setDoc(doc(db, 'users/emre'), user('Emre K.', 'emre@eposta.com', 'fieldTeam', { departmentId: 'fen-isleri' }));
    await setDoc(doc(db, 'users/ali'), user('Ali V.', 'ali@eposta.com', 'fieldTeam', { departmentId: 'elektrik-aydinlatma' }));
    await setDoc(doc(db, 'users/selin'), user('Selin T.', 'selin@eposta.com', 'observer'));
    await setDoc(doc(db, 'users/can'), user('Can B.', 'can@eposta.com', 'citizen'));
    await setDoc(doc(db, 'users/pasif'), user('Pasif V.', 'pasif@eposta.com', 'citizen', { active: false }));
    await setDoc(doc(db, 'departments/elektrik-aydinlatma'), { name: 'Elektrik ve Aydınlatma', order: 2, createdAt: new Date(0) });
    for (const [name, places] of [['cemeteries', cemeteries], ['graves', graves], ['transit_stops', transitStops]]) {
      for (const { id, latitude, longitude, ...place } of places) {
        await setDoc(doc(db, `${name}/${id}`), { ...place, location: new GeoPoint(latitude, longitude) });
      }
    }
    for (const [role, permissions] of Object.entries(rolePermissions)) {
      await setDoc(doc(db, `roles/${role}`), { permissions, updatedAt: new Date(0) });
    }
    for (const { id, ...category } of reportCategories) await setDoc(doc(db, `report_categories/${id}`), category);
  });
});

describe('users koleksiyonu', () => {
  test('AC-4.1 kayıt olan kişi kendi belgesini Vatandaş rolüyle açar', async () => {
    const db = signedIn('mehmet', 'mehmet@eposta.com');
    await assertSucceeds(setDoc(doc(db, 'users/mehmet'), citizenDoc({ email: 'mehmet@eposta.com' })));
  });

  test('AC-4.1 kayıtta kendine yönetici rolü veremez', async () => {
    const db = signedIn('mehmet', 'mehmet@eposta.com');
    await assertFails(setDoc(doc(db, 'users/mehmet'), citizenDoc({ email: 'mehmet@eposta.com', role: 'systemAdmin' })));
  });

  test('AC-4.1 başkası adına ya da farklı e-postayla belge açamaz', async () => {
    const db = signedIn('mehmet', 'mehmet@eposta.com');
    await assertFails(setDoc(doc(db, 'users/baskasi'), citizenDoc({ email: 'mehmet@eposta.com' })));
    await assertFails(setDoc(doc(db, 'users/mehmet'), citizenDoc({ email: 'baska@eposta.com' })));
  });

  test('AC-4.9 herkes yalnızca kendi belgesini okur', async () => {
    await assertSucceeds(getDoc(doc(signedIn('ayse'), 'users/ayse')));
    await assertFails(getDoc(doc(signedIn('ayse'), 'users/admin')));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'users/ayse')));
  });

  test('AC-4.11 aktif Sistem Yöneticisi tüm belgeleri okur, pasif yönetici okuyamaz', async () => {
    await assertSucceeds(getDoc(doc(signedIn('admin'), 'users/ayse')));
    await assertFails(getDoc(doc(signedIn('oldadmin'), 'users/ayse')));
  });

  test('AC-4.1 kişi adını ve telefonunu değiştirir, rolünü ve aktifliğini değiştiremez', async () => {
    const db = signedIn('ayse');
    await assertSucceeds(updateDoc(doc(db, 'users/ayse'), { name: 'Ayşe Demir', phone: '0 532 123 45 67', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { role: 'systemAdmin', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { active: false, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { departmentId: 'fen-isleri', updatedAt: serverTimestamp() }));
  });

  test('AC-4.9 kişi yalnızca kendi gördüğü durumları kaydeder', async () => {
    const seen = () => ({ seenStories: { 'nobetci-eczane': new Date(1), 'duyuru-1-program': new Date(2) }, updatedAt: serverTimestamp() });
    await assertSucceeds(updateDoc(doc(signedIn('ayse'), 'users/ayse'), seen()));
    await assertFails(updateDoc(doc(signedIn('ayse'), 'users/can'), seen()));
    await assertFails(updateDoc(doc(signedIn('ayse'), 'users/ayse'), { seenStories: 'hepsi', updatedAt: serverTimestamp() }));
    const tooMany = Object.fromEntries(Array.from({ length: 101 }, (_, i) => [`h${i}`, new Date(1)]));
    await assertFails(updateDoc(doc(signedIn('ayse'), 'users/ayse'), { seenStories: tooMany, updatedAt: serverTimestamp() }));
    // Yöneticinin rol değişikliği görülen durumlara takılmaz.
    await assertSucceeds(updateDoc(doc(signedIn('admin'), 'users/ayse'), { role: 'observer', updatedAt: serverTimestamp() }));
  });

  test('AC-4.11 Sistem Yöneticisi rol ve aktiflik değiştirir; kimse belge silemez', async () => {
    const admin = signedIn('admin');
    await assertSucceeds(updateDoc(doc(admin, 'users/ayse'), { role: 'observer', active: false, updatedAt: serverTimestamp() }));
    await assertFails(deleteDoc(doc(admin, 'users/ayse')));
    await assertFails(deleteDoc(doc(signedIn('ayse'), 'users/ayse')));
  });

  test('AC-4.11 yönetici personeli var olan bir birime bağlar', async () => {
    const admin = signedIn('admin');
    await assertSucceeds(updateDoc(doc(admin, 'users/ayse'), { role: 'fieldTeam', departmentId: 'fen-isleri', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/zeynep'), { departmentId: 'olmayan-birim', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/zeynep'), { departmentId: null, updatedAt: serverTimestamp() }));
  });

  test('AC-4.1 yönetici giriş adresini, kendi rolünü ve aktifliğini değiştiremez', async () => {
    const admin = signedIn('admin');
    await assertFails(updateDoc(doc(admin, 'users/ayse'), { email: 'baska@eposta.com', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/admin'), { role: 'observer', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(admin, 'users/admin'), { active: false, updatedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(doc(admin, 'users/admin'), { name: 'Murat Aydın', updatedAt: serverTimestamp() }));
  });

  test('AC-4.11 yeni personelin belgesini yalnızca aktif yönetici yazar', async () => {
    const staff = (extra = {}) => citizenDoc({ name: 'Deniz A.', email: 'deniz@eposta.com', role: 'fieldTeam', departmentId: 'fen-isleri', ...extra });
    await assertSucceeds(setDoc(doc(signedIn('admin'), 'users/deniz'), staff()));
    await assertFails(setDoc(doc(signedIn('admin'), 'users/deniz2'), staff({ departmentId: null })));
    await assertFails(setDoc(doc(signedIn('oldadmin'), 'users/deniz3'), staff()));
    await assertFails(setDoc(doc(signedIn('zeynep'), 'users/deniz4'), staff()));
  });

  test('AC-4.9 birim yöneticisi başka kullanıcıyı okuyamaz ve değiştiremez', async () => {
    const db = signedIn('zeynep');
    await assertFails(getDoc(doc(db, 'users/ayse')));
    await assertFails(updateDoc(doc(db, 'users/ayse'), { active: false, updatedAt: serverTimestamp() }));
  });

  test('AC-4.7 kuralı yazılmamış koleksiyonlar kapalıdır', async () => {
    await assertFails(getDoc(doc(signedIn('admin'), 'transit_cards/k1')));
  });
});

describe('departments koleksiyonu', () => {
  const department = (extra = {}) => ({ name: 'Zabıta', order: 8, createdAt: serverTimestamp(), ...extra });

  test('AC-4.11 oturum açmış herkes birimleri okur, misafir okuyamaz', async () => {
    await assertSucceeds(getDocs(collection(signedIn('ayse'), 'departments')));
    await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'departments')));
  });

  test('AC-4.11 birimi yalnızca aktif yönetici ekler ve siler, kimse adını değiştiremez', async () => {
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

  test('AC-4.11 oturum açmış herkes rolleri okur', async () => {
    await assertSucceeds(getDoc(doc(signedIn('ayse'), 'roles/unitManager')));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'roles/unitManager')));
  });

  test('AC-4.11 yönetici yetkileri değiştirir; Sistem Yöneticisi rolü kilitlidir', async () => {
    const admin = signedIn('admin');
    await assertSucceeds(setDoc(doc(admin, 'roles/unitManager'), role(['viewDepartmentTickets', 'viewAllTickets'])));
    await assertFails(setDoc(doc(admin, 'roles/unitManager'), role(['herSeyiYap'])));
    await assertFails(setDoc(doc(admin, 'roles/systemAdmin'), role([])));
    await assertFails(setDoc(doc(admin, 'roles/yeniRol'), role([])));
    await assertFails(deleteDoc(doc(admin, 'roles/unitManager')));
  });

  test('AC-4.11 yönetici olmayan rol yetkilerini değiştiremez', async () => {
    await assertFails(setDoc(doc(signedIn('zeynep'), 'roles/unitManager'), role(['viewAllTickets'])));
    await assertFails(setDoc(doc(signedIn('oldadmin'), 'roles/unitManager'), role(['viewAllTickets'])));
  });
});

// --- Talepler ---------------------------------------------------------------

const photo = (reportId, kind, uploadedBy, extra = {}) => ({
  reportId, kind, contentType: 'image/jpeg', data: Bytes.fromUint8Array(new Uint8Array([255, 216, 255])),
  uploadedBy, createdAt: serverTimestamp(), ...extra,
});

const activity = (ticketId, type, actorId, extra = {}) => ({
  ticketId, type, departmentId: 'fen-isleri', actorId, note: '', createdAt: serverTimestamp(), ...extra,
});

const newReport = (ownerId, lastActivityId, extra = {}) => ({
  ownerId, categoryId: 'yol-kaldirim', category: 'Yol & Kaldırım', title: 'Yol & Kaldırım bildirimi',
  address: 'Atatürk Caddesi No: 28', location: new GeoPoint(39.92, 32.85), note: 'Taş kırık.',
  status: 'received', departmentId: 'fen-isleri', supportCount: 0, likeCount: 0, hasPhoto: true,
  hasAfterPhoto: false, resolutionNote: '', previousReportTitle: null, lastActivityId,
  createdAt: serverTimestamp(), updatedAt: serverTimestamp(), completedAt: null, ...extra,
});

// Uygulamanın yaptığı gibi bildirim, işlem kaydı ve fotoğrafı birlikte yazar.
function sendReport(uid, { report = {}, log = {}, image = {}, skip = [] } = {}) {
  const db = signedIn(uid);
  const batch = writeBatch(db);
  batch.set(doc(db, 'reports/yeni'), newReport(uid, 'yeni-a1', report));
  if (!skip.includes('activity')) batch.set(doc(db, 'ticket_activities/yeni-a1'), activity('yeni', 'received', uid, log));
  if (!skip.includes('photo')) batch.set(doc(db, 'report_photos/yeni_before'), photo('yeni', 'before', uid, image));
  return batch.commit();
}

// Kurallar dışında, Ayşe'ye ait hazır bir bildirim.
const existingReport = (overrides = {}) => env.withSecurityRulesDisabled(async (context) => {
  const db = context.firestore();
  await setDoc(doc(db, 'reports/r1'), {
    ...newReport('ayse', 'r1-a0'), createdAt: new Date(0), updatedAt: new Date(0), ...overrides,
  });
  await setDoc(doc(db, 'ticket_activities/r1-a0'), { ...activity('r1', 'received', 'ayse'), createdAt: new Date(0), departmentId: overrides.departmentId ?? 'fen-isleri' });
});

// Personelin durum değişikliği: bildirim + işlem kaydı (+ fotoğraf, bildirim).
function advance(uid, status, type, { report = {}, log = {}, afterPhoto = false, notice = null } = {}) {
  const db = signedIn(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, 'reports/r1'), { status, lastActivityId: 'r1-a1', updatedAt: serverTimestamp(), ...report });
  batch.set(doc(db, 'ticket_activities/r1-a1'), activity('r1', type, uid, { departmentId: report.departmentId ?? 'fen-isleri', ...log }));
  if (afterPhoto) batch.set(doc(db, 'report_photos/r1_after'), photo('r1', 'after', uid));
  if (notice) {
    batch.set(doc(db, 'notifications/r1-a1'), {
      userId: 'ayse', kind: 'fieldTeam', title: 'Saha ekibi atandı', body: 'Ekip görevlendirildi.',
      reportId: 'r1', read: false, createdAt: serverTimestamp(), ...notice,
    });
  }
  return batch.commit();
}

describe('profile_photos koleksiyonu', () => {
  const profilePhoto = (overrides = {}) => ({
    contentType: 'image/jpeg', data: Bytes.fromUint8Array(new Uint8Array(1024)),
    updatedAt: serverTimestamp(), ...overrides,
  });
  const photoOf = (uid, owner = uid) => doc(signedIn(uid), `profile_photos/${owner}`);

  test('AC-4.9 herkes kendi fotoğrafını ekler, görür, değiştirir ve kaldırır', async () => {
    for (const uid of ['ayse', 'zeynep', 'emre', 'selin', 'admin']) {
      await assertSucceeds(getDoc(photoOf(uid)));
      await assertSucceeds(setDoc(photoOf(uid), profilePhoto()));
      await assertSucceeds(setDoc(photoOf(uid), profilePhoto({ data: Bytes.fromUint8Array(new Uint8Array(2048)) })));
      await assertSucceeds(getDoc(photoOf(uid)));
      await assertSucceeds(deleteDoc(photoOf(uid)));
    }
  });

  test('AC-4.9 başkasının fotoğrafı görülemez, değiştirilemez ve kaldırılamaz', async () => {
    await assertSucceeds(setDoc(photoOf('ayse'), profilePhoto()));
    for (const uid of ['can', 'zeynep', 'admin']) {
      await assertFails(getDoc(photoOf(uid, 'ayse')));
      await assertFails(getDocs(collection(signedIn(uid), 'profile_photos')));
      await assertFails(setDoc(photoOf(uid, 'ayse'), profilePhoto()));
      await assertFails(deleteDoc(photoOf(uid, 'ayse')));
    }
    const guest = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(guest, 'profile_photos/ayse')));
    await assertFails(setDoc(doc(guest, 'profile_photos/ayse'), profilePhoto()));
  });

  test('AC-4.9 büyük, başka türde ya da fazladan alanlı fotoğraf ve pasif hesap kabul edilmez', async () => {
    await assertFails(setDoc(photoOf('ayse'), profilePhoto({ data: Bytes.fromUint8Array(new Uint8Array(201 * 1024)) })));
    await assertFails(setDoc(photoOf('ayse'), profilePhoto({ data: 'metin' })));
    await assertFails(setDoc(photoOf('ayse'), profilePhoto({ contentType: 'image/png' })));
    await assertFails(setDoc(photoOf('ayse'), profilePhoto({ updatedAt: new Date(0) })));
    await assertFails(setDoc(photoOf('ayse'), profilePhoto({ ad: 'Ayşe' })));
    await assertFails(setDoc(photoOf('pasif'), profilePhoto()));
  });
});

describe('reports koleksiyonu', () => {
  test('AC-4.2 misafir haritadaki bildirimleri ve fotoğrafı görür, bildirim gönderemez', async () => {
    await existingReport();
    const guest = env.unauthenticatedContext().firestore();
    await assertSucceeds(getDocs(collection(guest, 'reports')));
    await assertSucceeds(getDoc(doc(guest, 'report_photos/r1_before')));
    await assertFails(getDocs(collection(guest, 'report_photos')));
    await assertFails(setDoc(doc(guest, 'reports/x'), newReport('misafir', 'a')));
  });

  test('AC-9.6 vatandaş bildirimini fotoğrafı ve işlem kaydıyla gönderir', async () => {
    await assertSucceeds(sendReport('ayse'));
  });

  test('AC-9.6 eksik ya da değiştirilmiş bildirim kabul edilmez', async () => {
    await assertFails(sendReport('ayse', { skip: ['photo'] }));
    await assertFails(sendReport('ayse', { skip: ['activity'] }));
    await assertFails(sendReport('ayse', { report: { ownerId: 'can' } }));
    await assertFails(sendReport('ayse', { report: { status: 'completed' } }));
    await assertFails(sendReport('ayse', { report: { supportCount: 50 } }));
    await assertFails(sendReport('ayse', { report: { departmentId: 'elektrik-aydinlatma' }, log: { departmentId: 'elektrik-aydinlatma' } }));
    await assertFails(sendReport('ayse', { report: { categoryId: 'olmayan' } }));
    await assertFails(sendReport('ayse', { report: { location: 'Ankara' } }));
    await assertFails(sendReport('ayse', { report: { telefon: '0532' } }));
    await assertFails(sendReport('ayse', { report: { note: 'x'.repeat(1001) } }));
    await assertFails(sendReport('ayse', { image: { contentType: 'image/png' } }));
    await assertFails(sendReport('ayse', { image: { data: Bytes.fromUint8Array(new Uint8Array(701 * 1024)) } }));
  });

  test('AC-4.2 personel ve pasif hesap bildirim gönderemez', async () => {
    await assertFails(sendReport('zeynep'));
    await assertFails(sendReport('pasif'));
  });

  test('AC-4.2 birim yöneticisi kendi biriminin talebini atar, başka birimin talebine dokunamaz', async () => {
    await existingReport();
    await assertFails(advance('hakan', 'assigned', 'assigned'));
    await assertSucceeds(advance('zeynep', 'assigned', 'assigned', { notice: {} }));
  });

  test('AC-4.2 atama başka bir birime yapılabilir ama var olan bir birim olmalıdır', async () => {
    await existingReport();
    await assertFails(advance('zeynep', 'assigned', 'assigned', { report: { departmentId: 'olmayan' } }));
    await assertSucceeds(advance('zeynep', 'assigned', 'assigned', { report: { departmentId: 'elektrik-aydinlatma' }, notice: {} }));
  });

  test('AC-4.2 saha ekibi yalnızca kendi biriminin görevini başlatır ve onaya gönderir', async () => {
    await existingReport({ status: 'assigned' });
    await assertFails(advance('ali', 'inProgress', 'started'));
    await assertFails(advance('zeynep', 'inProgress', 'started'));
    await assertSucceeds(advance('emre', 'inProgress', 'started', { notice: { title: 'Çalışma başladı' } }));
    await existingReport({ status: 'inProgress', lastActivityId: 'r1-a0' });
    await env.withSecurityRulesDisabled((context) => deleteDoc(doc(context.firestore(), 'ticket_activities/r1-a1')));
    await assertFails(advance('emre', 'awaitingApproval', 'submitted'));
    await assertFails(advance('emre', 'awaitingApproval', 'submitted', { report: { hasAfterPhoto: true }, log: { note: 'Bitti' } }));
    await assertSucceeds(advance('emre', 'awaitingApproval', 'submitted', { report: { hasAfterPhoto: true }, log: { note: 'Bitti' }, afterPhoto: true }));
  });

  test('AC-4.2 geri gönderilen işin çalışma fotoğrafı yenilenebilir', async () => {
    await existingReport({ status: 'inProgress', hasAfterPhoto: true });
    await env.withSecurityRulesDisabled((context) => setDoc(doc(context.firestore(), 'report_photos/r1_after'), photo('r1', 'after', 'emre')));
    await assertSucceeds(advance('emre', 'awaitingApproval', 'submitted', { report: { hasAfterPhoto: true }, log: { note: 'Düzeltildi' }, afterPhoto: true }));
  });

  test('AC-4.2 işi yönetici onaylar ya da notla geri gönderir; saha ekibi onaylayamaz', async () => {
    const approval = { report: { completedAt: serverTimestamp(), resolutionNote: 'Taş yenilendi.' }, notice: { kind: 'requestStatus', title: 'Bildiriminiz çözüldü' } };
    await existingReport({ status: 'awaitingApproval' });
    await assertFails(advance('emre', 'completed', 'approved', approval));
    await assertFails(advance('zeynep', 'assigned', 'returned'));
    await assertSucceeds(advance('zeynep', 'completed', 'approved', approval));
  });

  test('AC-4.2 yönetici eksik işi notuyla ekibe geri gönderir', async () => {
    await existingReport({ status: 'awaitingApproval' });
    await assertSucceeds(advance('zeynep', 'assigned', 'returned', { log: { note: 'Kenarı açık kalmış.' } }));
  });

  test('AC-4.2 adım atlanamaz, tamamlanan talep yeniden açılamaz', async () => {
    await existingReport();
    await assertFails(advance('zeynep', 'completed', 'approved', { report: { completedAt: serverTimestamp(), resolutionNote: '' } }));
    await assertFails(advance('emre', 'inProgress', 'started'));
    await existingReport({ status: 'completed' });
    await assertFails(advance('zeynep', 'assigned', 'assigned'));
  });

  test('AC-4.3 işlem kaydı olmadan ya da yanlış kayıtla durum değişmez', async () => {
    await existingReport();
    const db = signedIn('zeynep');
    await assertFails(updateDoc(doc(db, 'reports/r1'), { status: 'assigned', lastActivityId: 'yok', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'reports/r1'), { status: 'assigned', updatedAt: serverTimestamp() }));
    await assertFails(advance('zeynep', 'assigned', 'started'));
    await assertFails(advance('zeynep', 'assigned', 'assigned', { log: { actorId: 'emre' } }));
    await assertFails(advance('zeynep', 'assigned', 'assigned', { report: { title: 'Değişti' } }));
  });

  test('AC-4.2 gözlemci ve vatandaş durum değiştiremez, kimse bildirimi silemez', async () => {
    await existingReport();
    await assertFails(advance('selin', 'assigned', 'assigned'));
    await assertFails(advance('ayse', 'assigned', 'assigned'));
    await assertFails(deleteDoc(doc(signedIn('ayse'), 'reports/r1')));
    await assertFails(deleteDoc(doc(signedIn('admin'), 'reports/r1')));
  });

  test('AC-4.5 vatandaş kendi bildirimini ekip atanmadan önce iptal eder', async () => {
    await existingReport();
    await assertFails(advance('can', 'cancelled', 'cancelled'));
    await assertFails(advance('zeynep', 'cancelled', 'cancelled'));
    await assertFails(advance('admin', 'cancelled', 'cancelled'));
    await assertFails(advance('ayse', 'cancelled', 'approved'));
    await assertFails(advance('ayse', 'cancelled', 'cancelled', { report: { note: 'Değişti' } }));
    await assertFails(updateDoc(doc(signedIn('ayse'), 'reports/r1'), { status: 'cancelled', updatedAt: serverTimestamp() }));
    await assertSucceeds(advance('ayse', 'cancelled', 'cancelled'));
  });

  test('AC-4.5 ekip atanan ya da çözülen bildirim iptal edilemez', async () => {
    for (const status of ['assigned', 'inProgress', 'awaitingApproval', 'completed']) {
      await existingReport({ status });
      await assertFails(advance('ayse', 'cancelled', 'cancelled'));
    }
  });

  test('AC-4.5 iptal edilen bildirim atanamaz ve yeniden açılamaz', async () => {
    await existingReport({ status: 'cancelled' });
    await assertFails(advance('zeynep', 'assigned', 'assigned'));
    await assertFails(advance('admin', 'assigned', 'assigned'));
    await assertFails(advance('ayse', 'received', 'received'));
    await assertFails(advance('ayse', 'cancelled', 'cancelled'));
  });

  test('AC-4.2 Sistem Yöneticisi her birimin talebini atayabilir', async () => {
    await existingReport({ departmentId: 'elektrik-aydinlatma' });
    await assertSucceeds(advance('admin', 'assigned', 'assigned', { report: { departmentId: 'elektrik-aydinlatma' }, notice: {} }));
  });

  test('AC-9.6 bildirim fotoğrafı sonradan değiştirilemez, bildirimsiz fotoğraf yazılamaz', async () => {
    await assertSucceeds(sendReport('ayse'));
    await assertFails(setDoc(doc(signedIn('ayse'), 'report_photos/yeni_before'), photo('yeni', 'before', 'ayse')));
    await assertFails(setDoc(doc(signedIn('ayse'), 'report_photos/yok_before'), photo('yok', 'before', 'ayse')));
    await assertFails(setDoc(doc(signedIn('emre'), 'report_photos/yeni_after'), photo('yeni', 'after', 'emre')));
  });
});

describe('report_supports koleksiyonu', () => {
  // Tepki belgesi ve sayaç birlikte değişir.
  function react(uid, kind, by, { count = by, id = `r1_${uid}_${kind}` } = {}) {
    const db = signedIn(uid);
    const batch = writeBatch(db);
    const ref = doc(db, `report_supports/${id}`);
    if (by > 0) batch.set(ref, { reportId: 'r1', userId: uid, kind, createdAt: serverTimestamp() });
    else batch.delete(ref);
    batch.update(doc(db, 'reports/r1'), { [kind === 'like' ? 'likeCount' : 'supportCount']: increment(count) });
    return batch.commit();
  }

  test('AC-4.4 vatandaş başkasının açık bildirimini bir kez destekler ve geri alır', async () => {
    await existingReport();
    await assertSucceeds(getDoc(doc(signedIn('can'), 'report_supports/r1_can_support')));
    await assertSucceeds(react('can', 'support', 1));
    await assertFails(react('can', 'support', 1));
    await assertSucceeds(react('can', 'support', -1));
  });

  test('AC-4.4 sayaç şişirilemez, belge olmadan değişmez', async () => {
    await existingReport();
    await assertFails(react('can', 'support', 1, { count: 5 }));
    await assertFails(react('can', 'support', 1, { id: 'r1_can2_support' }));
    await assertFails(updateDoc(doc(signedIn('can'), 'reports/r1'), { supportCount: increment(1) }));
    await assertFails(setDoc(doc(signedIn('can'), 'report_supports/r1_can_support'), { reportId: 'r1', userId: 'can', kind: 'support', createdAt: serverTimestamp() }));
  });

  test('AC-4.4 kişi kendi açık bildirimini destekleyemez, çözülen bildirimini beğenebilir', async () => {
    await existingReport();
    await assertFails(react('ayse', 'support', 1));
    await assertFails(react('can', 'like', 1));
    await existingReport({ status: 'completed' });
    await assertSucceeds(react('ayse', 'like', 1));
    await assertFails(react('can', 'support', 1));
    await existingReport({ status: 'cancelled' });
    await assertFails(react('can', 'support', 1));
  });

  test('AC-4.4 personel destek veremez, kimse başkasının tepkisini göremez', async () => {
    await existingReport();
    await assertFails(react('zeynep', 'support', 1));
    await assertSucceeds(react('can', 'support', 1));
    await assertFails(getDoc(doc(signedIn('ayse'), 'report_supports/r1_can_support')));
    await assertSucceeds(getDocs(query(collection(signedIn('can'), 'report_supports'), where('userId', '==', 'can'))));
    await assertFails(getDocs(collection(signedIn('can'), 'report_supports')));
  });
});

describe('ticket_activities koleksiyonu', () => {
  const history = (db, departmentId) => getDocs(departmentId
    ? query(collection(db, 'ticket_activities'), where('departmentId', '==', departmentId), orderBy('createdAt', 'desc'))
    : query(collection(db, 'ticket_activities'), orderBy('createdAt', 'desc')));

  test('AC-4.2 personel yalnızca görebildiği birimin geçmişini okur', async () => {
    await existingReport();
    await assertSucceeds(history(signedIn('zeynep'), 'fen-isleri'));
    await assertSucceeds(history(signedIn('emre'), 'fen-isleri'));
    await assertSucceeds(history(signedIn('selin')));
    await assertSucceeds(history(signedIn('admin')));
    await assertFails(history(signedIn('hakan'), 'fen-isleri'));
    await assertFails(history(signedIn('zeynep')));
    await assertFails(history(signedIn('ayse'), 'fen-isleri'));
  });

  test('AC-4.3 geçmişe tek başına kayıt eklenemez, kayıt değiştirilemez ve silinemez', async () => {
    await existingReport();
    const db = signedIn('zeynep');
    await assertFails(setDoc(doc(db, 'ticket_activities/sahte'), activity('r1', 'assigned', 'zeynep')));
    await assertFails(updateDoc(doc(db, 'ticket_activities/r1-a0'), { note: 'değişti' }));
    await assertFails(deleteDoc(doc(signedIn('admin'), 'ticket_activities/r1-a0')));
  });
});

describe('notifications koleksiyonu', () => {
  test('AC-4.9 bildirim yalnızca işlemi yapan personelce, bildirimin sahibine yazılır', async () => {
    await existingReport();
    await assertFails(advance('zeynep', 'assigned', 'assigned', { notice: { userId: 'can' } }));
    await assertFails(setDoc(doc(signedIn('zeynep'), 'notifications/r1-a0'), {
      userId: 'ayse', kind: 'fieldTeam', title: 'Sahte', body: 'Sahte', reportId: 'r1', read: false, createdAt: serverTimestamp(),
    }));
    await assertSucceeds(advance('zeynep', 'assigned', 'assigned', { notice: {} }));
  });

  test('AC-4.9 vatandaş yalnızca kendi bildirimini okur ve okundu işaretler', async () => {
    await existingReport();
    await advance('zeynep', 'assigned', 'assigned', { notice: {} });
    const own = signedIn('ayse');
    await assertSucceeds(getDocs(query(collection(own, 'notifications'), where('userId', '==', 'ayse'))));
    await assertFails(getDoc(doc(signedIn('can'), 'notifications/r1-a1')));
    await assertFails(updateDoc(doc(own, 'notifications/r1-a1'), { body: 'değişti' }));
    await assertSucceeds(updateDoc(doc(own, 'notifications/r1-a1'), { read: true }));
    await assertFails(deleteDoc(doc(own, 'notifications/r1-a1')));
  });
});

describe('report_categories koleksiyonu', () => {
  test('AC-4.7 oturum açan okur, uygulamadan kimse değiştiremez', async () => {
    await assertSucceeds(getDocs(collection(signedIn('ayse'), 'report_categories')));
    await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'report_categories')));
    await assertFails(updateDoc(doc(signedIn('admin'), 'report_categories/aydinlatma'), { name: 'Lamba' }));
  });
});

// --- Cenaze duyuruları ve mezar yerleri ------------------------------------------

const noticePath = 'death_notices/duyuru-1';
const gravePath = 'graves/duyuru-1';
const day = 24 * 60 * 60 * 1000;
const daysLater = (days) => new Date(Date.now() + days * day);

const karsiyaka = cemeteries.find((item) => item.id === 'karsiyaka');
const cemeteryPoint = new GeoPoint(karsiyaka.latitude, karsiyaka.longitude);
const graveSpot = new GeoPoint(karsiyaka.latitude + 0.002, karsiyaka.longitude - 0.001);
const program = (ceremonyAt = daysLater(1), extra = {}) => ({
  ceremonyAt, listedAt: ceremonyAt, prayer: 'Öğle', mosque: 'Merkez Camii', cemeteryId: 'karsiyaka',
  cemetery: karsiyaka.name, cemeteryLocation: cemeteryPoint, ...extra,
});

// Programı henüz belli olmayan duyuru; [extra] ile program eklenir.
const notice = (ownerId, extra = {}) => ({
  ownerId, name: 'Hasan Örnek', ceremonyAt: null, prayer: '', mosque: '', cemeteryId: null, cemetery: '',
  cemeteryLocation: null, condolence: '', graveLocation: null, listedAt: serverTimestamp(),
  createdAt: serverTimestamp(), updatedAt: serverTimestamp(), ...extra,
});
const publish = (uid, extra = {}) => setDoc(doc(signedIn(uid), noticePath), notice(uid, extra));

// Kurallar dışında, Ayşe'nin üç gün önce yayımladığı duyuru.
const existingNotice = (extra = {}, grave = null) => env.withSecurityRulesDisabled(async (context) => {
  const db = context.firestore();
  const createdAt = daysLater(-3);
  await setDoc(doc(db, noticePath), notice('ayse', { createdAt, updatedAt: createdAt, listedAt: createdAt, ...extra }));
  if (grave) await setDoc(doc(db, gravePath), grave);
  else await deleteDoc(doc(db, gravePath));
});
const editNotice = (uid, data) => updateDoc(doc(signedIn(uid), noticePath), { updatedAt: serverTimestamp(), ...data });

const graveRecord = (burialDate, extra = {}) => ({
  name: 'Hasan Örnek', cemeteryId: 'karsiyaka', cemetery: karsiyaka.name, location: graveSpot, burialDate,
  searchKeys: ['ha', 'has', 'hasa', 'hasan'], ...extra,
});
function markGrave(uid, burialDate, { update = {}, grave = {}, withGrave = true } = {}) {
  const db = signedIn(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, noticePath), { graveLocation: graveSpot, updatedAt: serverTimestamp(), ...update });
  if (withGrave) batch.set(doc(db, gravePath), graveRecord(burialDate, grave));
  return batch.commit();
}
function removeNotice(uid, paths = [noticePath, gravePath]) {
  const db = signedIn(uid);
  const batch = writeBatch(db);
  for (const path of paths) batch.delete(doc(db, path));
  return batch.commit();
}

describe('death_notices koleksiyonu', () => {
  const list = (db, ...rest) => getDocs(query(collection(db, 'death_notices'), where('listedAt', '>=', new Date(0)), orderBy('listedAt', 'desc'), ...rest));

  test('AC-4.10 vatandaşın bildirimi onay beklemeden herkese açık duyuru olur', async () => {
    await assertSucceeds(publish('ayse', { ...program(), condolence: 'Lale Sokak No: 12' }));
    const guest = env.unauthenticatedContext().firestore();
    await assertSucceeds(getDoc(doc(guest, noticePath)));
    await assertSucceeds(list(guest, limit(100)));
    await assertFails(list(guest));
  });

  test('AC-4.10 program belli değilken de vefat bildirilir', async () => {
    await assertSucceeds(publish('ayse'));
  });

  test('AC-4.10 vatandaş kendi bildirimlerini listeler', async () => {
    await existingNotice();
    await assertSucceeds(getDocs(query(collection(signedIn('ayse'), 'death_notices'), where('ownerId', '==', 'ayse'), limit(100))));
  });

  test('AC-4.10 misafir, personel, pasif hesap ve başkası adına bildirim kabul edilmez', async () => {
    await assertFails(setDoc(doc(env.unauthenticatedContext().firestore(), noticePath), notice('misafir')));
    for (const uid of ['admin', 'zeynep', 'emre', 'selin', 'pasif']) await assertFails(publish(uid));
    await assertFails(publish('ayse', { ownerId: 'can' }));
  });

  test('AC-4.10 duyuruya kişisel bilgi ya da hazır mezar yeri eklenemez', async () => {
    await assertFails(publish('ayse', { phone: '0555 123 45 67' }));
    await assertFails(publish('ayse', { relationship: 'Çocuğu' }));
    await assertFails(publish('ayse', { name: '' }));
    await assertFails(publish('ayse', { condolence: 'x'.repeat(201) }));
    await assertFails(publish('ayse', { ...program(), graveLocation: graveSpot }));
  });

  test('AC-4.10 program eksik ya da uydurma olamaz', async () => {
    const broken = [
      { ceremonyAt: daysLater(1) },
      { mosque: 'Merkez Camii' },
      { listedAt: daysLater(20) },
      program(daysLater(1), { prayer: 'Gece' }),
      program(daysLater(1), { mosque: '' }),
      program(daysLater(1), { cemetery: 'Başka Mezarlık' }),
      program(daysLater(1), { cemeteryId: 'olmayan' }),
      program(daysLater(1), { cemeteryLocation: new GeoPoint(41, 29) }),
      program(daysLater(1), { listedAt: daysLater(5) }),
      program(daysLater(40)),
      program(daysLater(-2)),
    ];
    for (const extra of broken) await assertFails(publish('ayse', extra));
  });

  test('AC-4.10 programı sonradan yalnızca bildiren vatandaş ekler ve değiştirir', async () => {
    await existingNotice();
    for (const uid of ['can', 'admin', 'zeynep', 'selin']) await assertFails(editNotice(uid, program()));
    await assertSucceeds(editNotice('ayse', { ...program(), condolence: 'Gül Caddesi No: 4' }));
    await assertSucceeds(editNotice('ayse', program(daysLater(2), { prayer: 'İkindi' })));
    await assertFails(editNotice('ayse', program(daysLater(2), { cemetery: 'Başka Mezarlık' })));
  });

  test('AC-4.10 geçen günün programı eklenebilir, bildirimden önceki gün eklenemez', async () => {
    await existingNotice();
    await assertSucceeds(editNotice('ayse', program(daysLater(-1))));
    await assertFails(editNotice('ayse', program(daysLater(-5))));
  });

  test('AC-4.10 adı, sahibi ve bildirim tarihi değiştirilemez', async () => {
    await existingNotice(program());
    await assertFails(editNotice('ayse', { name: 'Başka Kişi' }));
    await assertFails(editNotice('ayse', { ownerId: 'can' }));
    await assertFails(editNotice('ayse', { createdAt: serverTimestamp() }));
    await assertFails(editNotice('ayse', { listedAt: daysLater(20) }));
  });

  test('AC-4.10 duyuruyu bildiren vatandaş ve Sistem Yöneticisi kaldırır', async () => {
    for (const uid of ['ayse', 'admin']) {
      await existingNotice(program());
      for (const other of ['can', 'zeynep', 'emre', 'selin', 'pasif']) await assertFails(removeNotice(other, [noticePath]));
      await assertFails(deleteDoc(doc(env.unauthenticatedContext().firestore(), noticePath)));
      await assertSucceeds(removeNotice(uid, [noticePath]));
    }
  });
});

describe('mezar yerinin kaydedilmesi', () => {
  const buried = daysLater(-1);

  test('AC-4.6 bildiren vatandaş mezarı haritada işaretler, kayıt herkesçe aranır', async () => {
    await existingNotice(program(buried));
    for (const uid of ['can', 'admin', 'zeynep', 'emre']) await assertFails(markGrave(uid, buried));
    await assertSucceeds(markGrave('ayse', buried));
    await assertSucceeds(getDoc(doc(env.unauthenticatedContext().firestore(), gravePath)));
  });

  test('AC-4.6 yanlış işaretlenen yer düzeltilir', async () => {
    await existingNotice({ ...program(buried), graveLocation: cemeteryPoint }, graveRecord(buried, { location: cemeteryPoint }));
    await assertFails(markGrave('can', buried));
    await assertSucceeds(markGrave('ayse', buried));
  });

  test('AC-4.6 programsız ya da cenaze günü gelmeden kaydedilemez', async () => {
    await existingNotice();
    await assertFails(markGrave('ayse', buried));
    await existingNotice(program(daysLater(3)));
    await assertFails(markGrave('ayse', daysLater(3)));
  });

  test('AC-4.6 mezarlığın dışındaki bir yer kabul edilmez', async () => {
    await existingNotice(program(buried));
    const far = new GeoPoint(karsiyaka.latitude + 0.05, karsiyaka.longitude);
    await assertFails(markGrave('ayse', buried, { update: { graveLocation: far }, grave: { location: far } }));
  });

  test('AC-4.6 duyuru ile mezar kaydı birlikte ve aynı bilgilerle yazılır', async () => {
    await existingNotice(program(buried));
    await assertFails(markGrave('ayse', buried, { withGrave: false }));
    await assertFails(setDoc(doc(signedIn('ayse'), gravePath), graveRecord(buried)));
    await assertFails(setDoc(doc(signedIn('ayse'), 'graves/yeni-kayit'), graveRecord(buried)));
    await assertFails(markGrave('ayse', buried, { grave: { name: 'Başka Kişi' } }));
    await assertFails(markGrave('ayse', buried, { grave: { location: cemeteryPoint } }));
    await assertFails(markGrave('ayse', buried, { grave: { burialDate: daysLater(-9) } }));
    await assertFails(markGrave('ayse', buried, { grave: { phone: '0555 123 45 67' } }));
    await assertFails(markGrave('ayse', buried, { grave: { searchKeys: [] } }));
    await assertFails(markGrave('ayse', buried, { update: { mosque: 'Başka Cami' } }));
  });

  test('AC-4.6 mezar yeri kaydedilince program değişmez, duyuru mezar kaydıyla kaldırılır', async () => {
    await existingNotice({ ...program(buried), graveLocation: graveSpot }, graveRecord(buried));
    await assertFails(editNotice('ayse', program(daysLater(1))));
    await assertFails(editNotice('ayse', { ...program(daysLater(1)), graveLocation: null }));
    await assertFails(removeNotice('ayse', [noticePath]));
    await assertFails(removeNotice('ayse', [gravePath]));
    await assertFails(removeNotice('can'));
    await assertSucceeds(removeNotice('ayse'));
  });

  test('AC-4.6 Sistem Yöneticisi duyuruyu mezar kaydıyla birlikte kaldırır, birini tek başına kaldıramaz', async () => {
    await existingNotice({ ...program(buried), graveLocation: graveSpot }, graveRecord(buried));
    await assertFails(removeNotice('admin', [noticePath]));
    await assertFails(removeNotice('admin', [gravePath]));
    for (const uid of ['zeynep', 'emre', 'selin']) await assertFails(removeNotice(uid));
    await assertSucceeds(removeNotice('admin'));
  });
});

describe('cemeteries ve graves koleksiyonları', () => {
  const search = (db, key, ...rest) => getDocs(query(collection(db, 'graves'), where('searchKeys', 'array-contains', key), ...rest));

  test('AC-4.7 misafir mezarlıkları okur ve mezar arar, tüm kayıtları indiremez', async () => {
    const guest = env.unauthenticatedContext().firestore();
    await assertSucceeds(getDocs(collection(guest, 'cemeteries')));
    await assertSucceeds(search(guest, 'mehmet', limit(50)));
    await assertFails(search(guest, 'mehmet'));
    await assertFails(getDocs(collection(guest, 'graves')));
  });

  test('AC-4.7 mezarlıklar ve hazır mezar kayıtları uygulamadan değiştirilemez', async () => {
    for (const uid of ['admin', 'zeynep', 'ayse']) {
      await assertFails(updateDoc(doc(signedIn(uid), 'cemeteries/karsiyaka'), { name: 'x' }));
      await assertFails(updateDoc(doc(signedIn(uid), 'graves/ornek-mezar-01'), { name: 'x' }));
      await assertFails(deleteDoc(doc(signedIn(uid), 'graves/ornek-mezar-01')));
    }
  });
});

describe('transit_stops ve transit_lines koleksiyonları', () => {
  test('AC-4.7 misafir durakları ve hatları okur, uygulamadan kimse değiştiremez', async () => {
    const guest = env.unauthenticatedContext().firestore();
    await assertSucceeds(getDocs(query(collection(guest, 'transit_stops'), orderBy('name'))));
    await assertSucceeds(getDocs(query(collection(guest, 'transit_lines'), orderBy('number'))));
    const { id, ...line } = transitLines[0];
    for (const uid of ['admin', 'zeynep', 'ayse']) {
      await assertFails(setDoc(doc(signedIn(uid), `transit_lines/${id}`), line));
      await assertFails(updateDoc(doc(signedIn(uid), 'transit_stops/kizilay'), { name: 'x' }));
      await assertFails(deleteDoc(doc(signedIn(uid), 'transit_stops/kizilay')));
    }
  });
});

const cardPath = (uid = 'ayse', number = '5406121234') => `transit_cards/${uid}_${number}`;
const newCard = (overrides = {}) => ({
  ownerId: 'ayse', number: '5406121234', balance: 0, active: true, lastTransactionId: null,
  createdAt: serverTimestamp(), updatedAt: serverTimestamp(), ...overrides,
});
const addCard = (uid = 'ayse', overrides = {}, path = cardPath()) => setDoc(doc(signedIn(uid), path), newCard(overrides));

// Uygulamadaki yükleme: bakiye ve hareket tek işlemde yazılır.
const topUp = (amount, { uid = 'ayse', id = 'yukleme-1', balance = amount, card = {}, record = {}, skipRecord = false, skipCard = false } = {}) => {
  const db = signedIn(uid);
  const batch = writeBatch(db);
  if (!skipCard) batch.update(doc(db, cardPath()), { balance, lastTransactionId: id, updatedAt: serverTimestamp(), ...card });
  if (!skipRecord) {
    batch.set(doc(db, `card_transactions/${id}`), {
      cardId: 'ayse_5406121234', ownerId: uid, type: 'topUp', amount, line: '', createdAt: serverTimestamp(), ...record,
    });
  }
  return batch.commit();
};

describe('transit_cards koleksiyonu', () => {
  test('AC-4.9 vatandaş kartını ekler, yalnızca kendisi görür', async () => {
    const db = signedIn('ayse');
    await assertSucceeds(getDoc(doc(db, cardPath())));
    await assertSucceeds(addCard());
    await assertSucceeds(getDocs(query(collection(db, 'transit_cards'), where('ownerId', '==', 'ayse'), where('active', '==', true), limit(1))));
    for (const uid of ['can', 'admin', 'zeynep']) {
      await assertFails(getDoc(doc(signedIn(uid), cardPath())));
      await assertFails(getDocs(query(collection(signedIn(uid), 'transit_cards'), where('ownerId', '==', 'ayse'))));
    }
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), cardPath())));
  });

  test('AC-4.9 hazır bakiyeli, hatalı numaralı ya da başkası adına kart eklenemez', async () => {
    await assertFails(addCard('ayse', { balance: 5000 }));
    await assertFails(addCard('ayse', { number: '5406' }, 'transit_cards/ayse_5406'));
    await assertFails(addCard('ayse', { number: '4111111111111111' }, 'transit_cards/ayse_4111111111111111'));
    await assertFails(addCard('ayse', { number: '5406129999' }));
    await assertFails(addCard('can'));
    await assertFails(addCard('pasif', { ownerId: 'pasif' }, cardPath('pasif')));
    await assertFails(addCard('ayse', { bankCard: '4111' }));
  });

  test('AC-4.9 kart kaldırılır ve yeniden eklenir, belgesi silinmez', async () => {
    await assertSucceeds(addCard());
    const ref = doc(signedIn('ayse'), cardPath());
    await assertSucceeds(updateDoc(ref, { active: false, updatedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(ref, { active: true, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { number: '5406120000', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(signedIn('can'), cardPath()), { active: false, updatedAt: serverTimestamp() }));
    await assertFails(deleteDoc(ref));
  });
});

describe('card_transactions koleksiyonu', () => {
  test('AC-4.4 bakiye yalnızca yükleme kaydıyla ve kayıttaki tutar kadar artar', async () => {
    await assertSucceeds(addCard());
    await assertFails(topUp(5000, { skipRecord: true }));
    await assertFails(topUp(5000, { skipCard: true }));
    await assertFails(topUp(5000, { balance: 9000 }));
    await assertSucceeds(topUp(5000));
    // Aynı kayıtla ikinci kez yüklenemez.
    await assertFails(topUp(5000, { balance: 10000 }));
    await assertFails(topUp(5000, { balance: 10000, skipRecord: true }));
    await assertSucceeds(topUp(2000, { id: 'yukleme-2', balance: 7000 }));
  });

  test('AC-4.4 tutar sınırları ve en yüksek bakiye korunur', async () => {
    await assertSucceeds(addCard());
    for (const amount of [0, -5000, 999, 100001, 1000.5]) await assertFails(topUp(amount));
    for (let i = 1; i <= 5; i++) await assertSucceeds(topUp(100000, { id: `y-${i}`, balance: i * 100000 }));
    await assertFails(topUp(1000, { id: 'y-6', balance: 501000 }));
  });

  test('AC-4.4 biniş kaydı uydurulamaz, başkasının ya da kaldırılmış karta yüklenemez', async () => {
    await assertSucceeds(addCard());
    await assertFails(topUp(5000, { record: { type: 'ride' }, balance: -5000 }));
    await assertFails(topUp(5000, { record: { line: '101 · Ulus' } }));
    await assertFails(topUp(5000, { uid: 'can' }));
    await assertFails(topUp(5000, { card: { active: false } }));
    await updateDoc(doc(signedIn('ayse'), cardPath()), { active: false, updatedAt: serverTimestamp() });
    await assertFails(topUp(5000));
  });

  test('AC-4.9 hareketleri yalnızca kart sahibi okur, kimse değiştiremez', async () => {
    await assertSucceeds(addCard());
    await assertSucceeds(topUp(5000));
    const history = (uid, ...rest) => getDocs(query(collection(signedIn(uid), 'card_transactions'),
      where('ownerId', '==', 'ayse'), where('cardId', '==', 'ayse_5406121234'), ...rest));
    await assertSucceeds(history('ayse', orderBy('createdAt', 'desc'), limit(20)));
    await assertFails(history('ayse'));
    await assertFails(history('can', limit(20)));
    await assertFails(history('admin', limit(20)));
    const ref = doc(signedIn('ayse'), 'card_transactions/yukleme-1');
    await assertFails(updateDoc(ref, { amount: 1 }));
    await assertFails(deleteDoc(ref));
  });
});

describe('news, city_stories, pharmacies, duty_pharmacies, city_places ve help_articles koleksiyonları', () => {
  const geoPoint = (latitude, longitude) => new GeoPoint(latitude, longitude);
  // Yerleri konumuyla yazılan toplanma durumu.
  const story = demoStoryDocuments({ now: new Date(), geoPoint }).find((item) => item.places);
  const contents = [['news', news[0], 'publishedAt'], ['city_stories', story, 'publishedAt'], ['pharmacies', pharmacies[0], 'order'], ['duty_pharmacies', dutyRosters[0], 'weekday'], ['city_places', cityPlaces[0], 'order'], ['help_articles', helpArticles[0], 'order']];

  test('AC-4.7 misafir dahil herkes okur, yönetici dahil kimse uygulamadan yazamaz', async () => {
    const guest = env.unauthenticatedContext().firestore();
    for (const [name, { id, ...item }, order] of contents) {
      await env.withSecurityRulesDisabled((context) => setDoc(doc(context.firestore(), `${name}/${id}`), item));
      await assertSucceeds(getDocs(query(collection(guest, name), orderBy(order, 'desc'), limit(5))));
      for (const db of [guest, signedIn('ayse'), signedIn('admin')]) {
        await assertFails(setDoc(doc(db, `${name}/yeni`), item));
        await assertFails(updateDoc(doc(db, `${name}/${id}`), { order: 9 }));
        await assertFails(deleteDoc(doc(db, `${name}/${id}`)));
      }
    }
  });
});
