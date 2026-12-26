// Demo vatandaşın örnek ulaşım kartı. Biniş kayıtlarını gerçek sistemde
// otobüsteki kart okuyucular yazar; burada örnek olarak hazırdır. Tutarlar
// kuruştur ve bakiye, hareketlerin toplamına eşittir.
import { transitLines } from './city_data.mjs';

const ownerId = 'u-citizen';
const number = '5406121234';
const fare = 1750;

// [kaç gün önce, saat, dakika, hat ya da yüklenen tutar]
const history = [
  [1, 17, 40, '102'],
  [1, 8, 12, '101'],
  [2, 18, 25, '103'],
  [2, 18, 5, 10000],
  [3, 8, 14, '101'],
  [6, 12, 30, 10000],
];

export const demoCardId = `${ownerId}_${number}`;

export function demoCardDocuments({ now }) {
  const transactions = history.map(([days, hour, minute, entry], index) => {
    const topUp = typeof entry === 'number';
    const line = transitLines.find((item) => item.number === entry);
    return {
      id: `ornek-hareket-0${index + 1}`,
      cardId: demoCardId,
      ownerId,
      type: topUp ? 'topUp' : 'ride',
      amount: topUp ? entry : fare,
      line: topUp ? '' : `${line.number} · ${line.name}`,
      createdAt: new Date(now.getFullYear(), now.getMonth(), now.getDate() - days, hour, minute),
    };
  });
  return {
    card: {
      ownerId,
      number,
      balance: transactions.reduce((sum, item) => sum + (item.type === 'topUp' ? item.amount : -item.amount), 0),
      active: true,
      lastTransactionId: transactions[0].id,
      createdAt: transactions.at(-1).createdAt,
      updatedAt: transactions[0].createdAt,
    },
    transactions,
  };
}
