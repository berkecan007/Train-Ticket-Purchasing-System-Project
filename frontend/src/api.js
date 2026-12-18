/*
  Veri katmanı: sitenin tüm veri istekleri buradan geçer.

  İki çalışma şekli vardır:
    1. Sunucu modu  : Flask API'ye (backend/app/api.py) istek atar, veriler PostgreSQL'den gelir.
    2. Örnek veri   : Sunucu olmadan çalışır (index.html'e çift tıklayınca veya adresin sonuna ?sample yazınca).

  İki mod da aynı biçimde cevap verir, bu yüzden app.js hangisinin kullanıldığını bilmek zorunda değildir.

  Fonksiyonlar:
    getStations()                              -> [{ id, name }]
    searchJourneys(from, to, date)             -> [{ tripId, name, depart, arrive, nextDay, duration, prices }]
    getOccupiedSeats(tripId, wagonNo, from, to) -> ['1A', '3B', ...]
    createBooking(bilgiler)                    -> { reference, price }
  (from ve to istasyon numaralarıdır: 1 = Gaziantep ... 12 = Muğla)
*/

// Sayfa http veya https ile açıldıysa sunucu, dosya olarak açıldıysa örnek veri kullanılır.
const USE_SAMPLE_DATA =
  !['http:', 'https:'].includes(location.protocol) ||
  new URLSearchParams(location.search).has('sample');

/* ---------- 1. Sunucu modu ---------- */

// Tek bir istek atar. Hata olursa kullanıcıya gösterilecek bir mesajla Error fırlatır.
async function request(url, options) {
  let response;
  try {
    response = await fetch(url, options);
  } catch {
    throw new Error('Could not reach the server. Make sure the backend is running.');
  }
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(data.error || 'Something went wrong. Please try again.');
  }
  return data;
}

const serverApi = {
  getStations() {
    return request('/api/stations');
  },

  searchJourneys(from, to, date) {
    return request(`/api/journeys?from=${from}&to=${to}&date=${date}`);
  },

  async getOccupiedSeats(tripId, wagonNo, from, to) {
    const data = await request(`/api/seats?tripId=${tripId}&wagon=${wagonNo}&from=${from}&to=${to}`);
    return data.occupied;
  },

  createBooking(booking) {
    return request('/api/bookings', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(booking)
    });
  },

  segmentNote(fromName, toName) {
    return `Occupied seats are read from the database for the selected segment. A seat is blocked ` +
      `only when an existing ticket overlaps ${fromName}–${toName}.`;
  }
};

/* ---------- 2. Örnek veri modu ---------- */

const sampleStations = ['Gaziantep', 'İslahiye', 'Osmaniye', 'Adana', 'Tarsus', 'Mersin',
  'Tece', 'Alanya', 'Antalya', 'Döşemealtı', 'Kaş', 'Muğla'];

// Gaziantep'ten itibaren kilometre (veritabanındaki route_stops tablosuyla aynı)
const sampleKm = [0, 60, 130, 220, 260, 285, 305, 630, 755, 775, 960, 1175];

// Örnek trenler: kalkış saati ilk istasyondan, hız ve fiyat tren türüne göre
const sampleTrains = [
  { tripId: 1, code: 'F-101', type: 'Fast', depart: '08:00', speed: 120, base: 40, perKm: 2 },
  { tripId: 2, code: 'F-102', type: 'Fast', depart: '16:00', speed: 120, base: 40, perKm: 2 },
  { tripId: 3, code: 'N-103', type: 'Normal', depart: '19:00', speed: 70, base: 25, perKm: 1 }
];

const sampleClassMultiplier = { Economy: 1, Business: 1.8 };

// Örnek dolu koltuklar: [biniş durağı, iniş durağı] (durak numaraları 1'den başlar)
const sampleReserved = {
  '1A': [1, 4],
  '2B': [6, 9],
  '3A': [2, 5],
  '4B': [8, 11]
};

// Gidiş yönünde mi (Gaziantep → Muğla), dönüş yönünde mi?
const isForward = (from, to) => from < to;

// İstasyonun, gidilen yöndeki durak numarası (1-12)
const stopNumber = (stationId, forward) => (forward ? stationId : 13 - stationId);

// İstasyonun, gidilen yönde başlangıçtan kaç km uzakta olduğu
const kmOnRoute = (stationId, forward) =>
  forward ? sampleKm[stationId - 1] : sampleKm[11] - sampleKm[stationId - 1];

const twoDigits = number => String(number).padStart(2, '0');
const clock = minutes => `${twoDigits(Math.floor(minutes / 60) % 24)}:${twoDigits(minutes % 60)}`;

const sampleApi = {
  getStations() {
    return Promise.resolve(sampleStations.map((name, index) => ({ id: index + 1, name })));
  },

  searchJourneys(from, to) {
    const forward = isForward(from, to);
    const distance = Math.abs(sampleKm[to - 1] - sampleKm[from - 1]);

    const list = sampleTrains.map(train => {
      const [hour, minute] = train.depart.split(':').map(Number);
      const departMinutes = hour * 60 + minute + Math.round(kmOnRoute(from, forward) / train.speed * 60);
      const travelMinutes = Math.round(distance / train.speed * 60);
      const arriveMinutes = departMinutes + travelMinutes;
      const economy = train.base + distance * train.perKm;

      return {
        tripId: train.tripId,
        name: `${train.code} · ${train.type}`,
        depart: clock(departMinutes),
        arrive: clock(arriveMinutes),
        nextDay: Math.floor(arriveMinutes / 1440) > Math.floor(departMinutes / 1440),
        duration: `${Math.floor(travelMinutes / 60)}h ${twoDigits(travelMinutes % 60)}m`,
        prices: {
          Economy: Math.round(economy * sampleClassMultiplier.Economy),
          Business: Math.round(economy * sampleClassMultiplier.Business)
        }
      };
    });
    return Promise.resolve(list);
  },

  getOccupiedSeats(tripId, wagonNo, from, to) {
    const forward = isForward(from, to);
    const fromStop = stopNumber(from, forward);
    const toStop = stopNumber(to, forward);

    const occupied = Object.entries(sampleReserved)
      .filter(([, [reservedFrom, reservedTo]]) => !(reservedTo <= fromStop || toStop <= reservedFrom))
      .map(([seat]) => seat);
    return Promise.resolve(occupied);
  },

  createBooking(booking) {
    const train = sampleTrains.find(item => item.tripId === booking.tripId);
    const distance = Math.abs(sampleKm[booking.to - 1] - sampleKm[booking.from - 1]);
    const className = booking.wagon === 1 ? 'Business' : 'Economy';
    const price = (train.base + distance * train.perKm) * sampleClassMultiplier[className];

    return Promise.resolve({
      reference: `RAIL-${Math.random().toString(36).slice(2, 8).toUpperCase()}`,
      price: Math.round(price)
    });
  },

  segmentNote(fromName, toName) {
    const examples = Object.entries(sampleReserved)
      .map(([seat, [from, to]]) => `${seat}: ${sampleStations[from - 1]}–${sampleStations[to - 1]}`)
      .join(' · ');
    return `Sample occupied intervals: ${examples}. A seat is blocked only when its interval ` +
      `overlaps ${fromName}–${toName}. This is simulated in JavaScript; it does not query the database.`;
  }
};

/* ---------- 3. Kullanılacak modu seç ---------- */

const api = USE_SAMPLE_DATA ? sampleApi : serverApi;
