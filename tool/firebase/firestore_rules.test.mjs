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
  Bytes, GeoPoint, collection, deleteDoc, doc, getDoc, getDocs, increment, orderBy, query,
  serverTimestamp, setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore';

import { reportCategories, rolePermissions } from './base_data.mjs';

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
    for (const [role, permissions] of Object.entries(rolePermissions)) {
      await setDoc(doc(db, `roles/${role}`), { permissions, updatedAt: new Date(0) });
    }
    for (const { id, ...category } of reportCategories) await setDoc(doc(db, `report_categories/${id}`), category);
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
    await assertFails(getDoc(doc(signedIn('admin'), 'transit_cards/k1')));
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

describe('reports koleksiyonu', () => {
  test('misafir haritadaki bildirimleri ve fotoğrafı görür, bildirim gönderemez', async () => {
    await existingReport();
    const guest = env.unauthenticatedContext().firestore();
    await assertSucceeds(getDocs(collection(guest, 'reports')));
    await assertSucceeds(getDoc(doc(guest, 'report_photos/r1_before')));
    await assertFails(getDocs(collection(guest, 'report_photos')));
    await assertFails(setDoc(doc(guest, 'reports/x'), newReport('misafir', 'a')));
  });

  test('vatandaş bildirimini fotoğrafı ve işlem kaydıyla gönderir', async () => {
    await assertSucceeds(sendReport('ayse'));
  });

  test('eksik ya da değiştirilmiş bildirim kabul edilmez', async () => {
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

  test('personel ve pasif hesap bildirim gönderemez', async () => {
    await assertFails(sendReport('zeynep'));
    await assertFails(sendReport('pasif'));
  });

  test('birim yöneticisi kendi biriminin talebini atar, başka birimin talebine dokunamaz', async () => {
    await existingReport();
    await assertFails(advance('hakan', 'assigned', 'assigned'));
    await assertSucceeds(advance('zeynep', 'assigned', 'assigned', { notice: {} }));
  });

  test('atama başka bir birime yapılabilir ama var olan bir birim olmalıdır', async () => {
    await existingReport();
    await assertFails(advance('zeynep', 'assigned', 'assigned', { report: { departmentId: 'olmayan' } }));
    await assertSucceeds(advance('zeynep', 'assigned', 'assigned', { report: { departmentId: 'elektrik-aydinlatma' }, notice: {} }));
  });

  test('saha ekibi yalnızca kendi biriminin görevini başlatır ve onaya gönderir', async () => {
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

  test('geri gönderilen işin çalışma fotoğrafı yenilenebilir', async () => {
    await existingReport({ status: 'inProgress', hasAfterPhoto: true });
    await env.withSecurityRulesDisabled((context) => setDoc(doc(context.firestore(), 'report_photos/r1_after'), photo('r1', 'after', 'emre')));
    await assertSucceeds(advance('emre', 'awaitingApproval', 'submitted', { report: { hasAfterPhoto: true }, log: { note: 'Düzeltildi' }, afterPhoto: true }));
  });

  test('işi yönetici onaylar ya da notla geri gönderir; saha ekibi onaylayamaz', async () => {
    const approval = { report: { completedAt: serverTimestamp(), resolutionNote: 'Taş yenilendi.' }, notice: { kind: 'requestStatus', title: 'Bildiriminiz çözüldü' } };
    await existingReport({ status: 'awaitingApproval' });
    await assertFails(advance('emre', 'completed', 'approved', approval));
    await assertFails(advance('zeynep', 'assigned', 'returned'));
    await assertSucceeds(advance('zeynep', 'completed', 'approved', approval));
  });

  test('yönetici eksik işi notuyla ekibe geri gönderir', async () => {
    await existingReport({ status: 'awaitingApproval' });
    await assertSucceeds(advance('zeynep', 'assigned', 'returned', { log: { note: 'Kenarı açık kalmış.' } }));
  });

  test('adım atlanamaz, tamamlanan talep yeniden açılamaz', async () => {
    await existingReport();
    await assertFails(advance('zeynep', 'completed', 'approved', { report: { completedAt: serverTimestamp(), resolutionNote: '' } }));
    await assertFails(advance('emre', 'inProgress', 'started'));
    await existingReport({ status: 'completed' });
    await assertFails(advance('zeynep', 'assigned', 'assigned'));
  });

  test('işlem kaydı olmadan ya da yanlış kayıtla durum değişmez', async () => {
    await existingReport();
    const db = signedIn('zeynep');
    await assertFails(updateDoc(doc(db, 'reports/r1'), { status: 'assigned', lastActivityId: 'yok', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'reports/r1'), { status: 'assigned', updatedAt: serverTimestamp() }));
    await assertFails(advance('zeynep', 'assigned', 'started'));
    await assertFails(advance('zeynep', 'assigned', 'assigned', { log: { actorId: 'emre' } }));
    await assertFails(advance('zeynep', 'assigned', 'assigned', { report: { title: 'Değişti' } }));
  });

  test('gözlemci ve vatandaş durum değiştiremez, kimse bildirimi silemez', async () => {
    await existingReport();
    await assertFails(advance('selin', 'assigned', 'assigned'));
    await assertFails(advance('ayse', 'assigned', 'assigned'));
    await assertFails(deleteDoc(doc(signedIn('ayse'), 'reports/r1')));
    await assertFails(deleteDoc(doc(signedIn('admin'), 'reports/r1')));
  });

  test('Sistem Yöneticisi her birimin talebini atayabilir', async () => {
    await existingReport({ departmentId: 'elektrik-aydinlatma' });
    await assertSucceeds(advance('admin', 'assigned', 'assigned', { report: { departmentId: 'elektrik-aydinlatma' }, notice: {} }));
  });

  test('bildirim fotoğrafı sonradan değiştirilemez, bildirimsiz fotoğraf yazılamaz', async () => {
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

  test('vatandaş başkasının açık bildirimini bir kez destekler ve geri alır', async () => {
    await existingReport();
    await assertSucceeds(getDoc(doc(signedIn('can'), 'report_supports/r1_can_support')));
    await assertSucceeds(react('can', 'support', 1));
    await assertFails(react('can', 'support', 1));
    await assertSucceeds(react('can', 'support', -1));
  });

  test('sayaç şişirilemez, belge olmadan değişmez', async () => {
    await existingReport();
    await assertFails(react('can', 'support', 1, { count: 5 }));
    await assertFails(react('can', 'support', 1, { id: 'r1_can2_support' }));
    await assertFails(updateDoc(doc(signedIn('can'), 'reports/r1'), { supportCount: increment(1) }));
    await assertFails(setDoc(doc(signedIn('can'), 'report_supports/r1_can_support'), { reportId: 'r1', userId: 'can', kind: 'support', createdAt: serverTimestamp() }));
  });

  test('kişi kendi açık bildirimini destekleyemez, çözülen bildirimini beğenebilir', async () => {
    await existingReport();
    await assertFails(react('ayse', 'support', 1));
    await assertFails(react('can', 'like', 1));
    await existingReport({ status: 'completed' });
    await assertSucceeds(react('ayse', 'like', 1));
    await assertFails(react('can', 'support', 1));
  });

  test('personel destek veremez, kimse başkasının tepkisini göremez', async () => {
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

  test('personel yalnızca görebildiği birimin geçmişini okur', async () => {
    await existingReport();
    await assertSucceeds(history(signedIn('zeynep'), 'fen-isleri'));
    await assertSucceeds(history(signedIn('emre'), 'fen-isleri'));
    await assertSucceeds(history(signedIn('selin')));
    await assertSucceeds(history(signedIn('admin')));
    await assertFails(history(signedIn('hakan'), 'fen-isleri'));
    await assertFails(history(signedIn('zeynep')));
    await assertFails(history(signedIn('ayse'), 'fen-isleri'));
  });

  test('geçmişe tek başına kayıt eklenemez, kayıt değiştirilemez ve silinemez', async () => {
    await existingReport();
    const db = signedIn('zeynep');
    await assertFails(setDoc(doc(db, 'ticket_activities/sahte'), activity('r1', 'assigned', 'zeynep')));
    await assertFails(updateDoc(doc(db, 'ticket_activities/r1-a0'), { note: 'değişti' }));
    await assertFails(deleteDoc(doc(signedIn('admin'), 'ticket_activities/r1-a0')));
  });
});

describe('notifications koleksiyonu', () => {
  test('bildirim yalnızca işlemi yapan personelce, bildirimin sahibine yazılır', async () => {
    await existingReport();
    await assertFails(advance('zeynep', 'assigned', 'assigned', { notice: { userId: 'can' } }));
    await assertFails(setDoc(doc(signedIn('zeynep'), 'notifications/r1-a0'), {
      userId: 'ayse', kind: 'fieldTeam', title: 'Sahte', body: 'Sahte', reportId: 'r1', read: false, createdAt: serverTimestamp(),
    }));
    await assertSucceeds(advance('zeynep', 'assigned', 'assigned', { notice: {} }));
  });

  test('vatandaş yalnızca kendi bildirimini okur ve okundu işaretler', async () => {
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
  test('oturum açan okur, uygulamadan kimse değiştiremez', async () => {
    await assertSucceeds(getDocs(collection(signedIn('ayse'), 'report_categories')));
    await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'report_categories')));
    await assertFails(updateDoc(doc(signedIn('admin'), 'report_categories/aydinlatma'), { name: 'Lamba' }));
  });
});
