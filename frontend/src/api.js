/*
  Veri katmanı: sitenin tüm veri istekleri buradan geçer.

  İki çalışma şekli vardır:
    1. Sunucu modu : Backend API'ye istek atar (adresler docs/api.md dosyasındaki taslağa göredir).
    2. Örnek veri  : Backend olmadan çalışır, veriler bu dosyanın içindedir.

  Hangi mod kullanılır?
    - Adrese ?api eklenirse    -> sunucu modu
    - Adrese ?sample eklenirse -> örnek veri
    - Hiçbiri yoksa: index.html'e çift tıklayıp dosya olarak açtıysan örnek veri,
      bir web sunucusu üzerinden (http://...) açtıysan sunucu modu.

  İki mod da aynı biçimde cevap verir, bu yüzden app.js hangisinin kullanıldığını bilmez.

  Fonksiyonlar (journey = searchJourneys'in döndürdüğü sefer nesnesi):
    getStations()                      -> [{ id, name }]
    searchJourneys(from, to, date)     -> [{ tripId, fromStop, toStop, name, depart, arrive, nextDay,
                                             duration, distanceKm, prices: { Economy, Business } }]
    getOccupiedSeats(journey, wagonNo) -> ['1A', '3B', ...]
    createBooking({ journey, wagon, seat, passenger }) -> { reference, price }
  (from ve to istasyon numaralarıdır: 1 = Gaziantep ... 12 = Muğla)
*/

// Backend'in adresi. Backend başka bir portta çalışıyorsa sadece bu satırı değiştirin.
const API_BASE = 'http://localhost:8000/api';

const query = new URLSearchParams(location.search);
const USE_SAMPLE_DATA = query.has('sample') ||
  (!query.has('api') && !['http:', 'https:'].includes(location.protocol));

/* ---------- 1. Sunucu modu ---------- */

// Tek bir istek atar. Hata olursa kullanıcıya gösterilecek bir mesajla Error fırlatır.
async function request(path, options) {
  let response;
  try {
    response = await fetch(API_BASE + path, options);
  } catch {
    throw new Error('Could not reach the server. Make sure the backend is running.');
  }
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    // Hata biçimi: { "code": "PRICE_CHANGED", "error": "...", "current_price_tl": ... }
    // veya { "error": { "code": "SEAT_TAKEN", "message": "..." } }
    const message = data.error && data.error.message ? data.error.message : data.error;
    const error = new Error(message || 'Something went wrong. Please try again.');
    error.status = response.status;
    error.code = data.code || (data.error && data.error.code);
    if (data.current_price_tl !== undefined) {
      error.currentPriceTl = data.current_price_tl;
    } else if (data.currentPrice !== undefined) {
      error.currentPriceTl = data.currentPrice;
    }
   throw error;
  }
  return data;
}
// "2026-12-20T08:00:00" -> "08:00"
const timeOf = isoText => (isoText ? isoText.slice(11, 16) : null);

// Koltuk numaralarından (ör. "5A") veritabanındaki seat_id'ye ulaşmak için bellekte tutulur.
// Anahtar: "seferNo:vagonNo:koltuk"
const seatIds = {};

const serverApi = {
  async getStations() {
    const stations = await request('/stations');
    return stations.map(station => ({ id: station.station_id, name: station.name }));
  },

  async searchJourneys(from, to, date) {
    const trips = await request(`/trips?from_station=${from}&to_station=${to}&date=${date}`);

    return trips.map(trip => {
      // classes: [{ class_name: 'Economy', price_tl: 240 }, ...] -> { Economy: 240 }
      const prices = {};
      trip.classes.forEach(item => { prices[item.class_name] = Number(item.price_tl); });

      return {
        tripId: trip.trip_id,
        fromStop: trip.from_stop,
        toStop: trip.to_stop,
        name: trip.train_name,
        depart: timeOf(trip.departure_time),
        arrive: timeOf(trip.arrival_time), // backend henüz göndermiyorsa null
        nextDay: Boolean(trip.arrival_time) && trip.arrival_time.slice(0, 10) > trip.departure_time.slice(0, 10),
        duration: null, // backend süre göndermiyor
        distanceKm: trip.distance_km,
        prices
      };
    });
  },

  async getOccupiedSeats(journey, wagonNo) {
    const data = await request(
      `/trips/${journey.tripId}/seats?from_stop=${journey.fromStop}&to_stop=${journey.toStop}`);

    const occupied = [];
    data.wagons.forEach(wagon => {
      wagon.seats.forEach(seat => {
        // Rezervasyon seat_id ile yapılacağı için hepsini hatırlıyoruz
        seatIds[`${journey.tripId}:${wagon.wagon_number}:${seat.seat_number}`] = seat.seat_id;
        if (wagon.wagon_number === wagonNo && seat.status === 'occupied') {
          occupied.push(seat.seat_number);
        }
      });
    });
    return occupied;
  },

  async createBooking({ journey, wagon, seat, passenger }) {
    const seatId = seatIds[`${journey.tripId}:${wagon.wagonNo}:${seat}`];
    if (!seatId) throw new Error('Seat information is missing. Please select the seat again.');

    const booking = await request('/bookings', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        trip_id: journey.tripId,
        seat_id: seatId,
        from_stop: journey.fromStop,
        to_stop: journey.toStop,
        passenger_name: passenger.name,
        // Fiyat bu arada değişmişse backend 409 PRICE_CHANGED döner
        expected_price_tl: journey.prices[wagon.className]
      })
    });

    return {
      reference: `RAIL-${String(booking.booking_id).padStart(6, '0')}`,
      price: Number(booking.price_tl)
    };
  },

  segmentNote(fromName, toName) {
    return `Occupied seats come from the backend for the selected segment. A seat is blocked ` +
      `only when an existing booking overlaps ${fromName}–${toName}.`;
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
        fromStop: stopNumber(from, forward),
        toStop: stopNumber(to, forward),
        name: `${train.code} · ${train.type}`,
        depart: clock(departMinutes),
        arrive: clock(arriveMinutes),
        nextDay: Math.floor(arriveMinutes / 1440) > Math.floor(departMinutes / 1440),
        duration: `${Math.floor(travelMinutes / 60)}h ${twoDigits(travelMinutes % 60)}m`,
        distanceKm: distance,
        prices: {
          Economy: Math.round(economy * sampleClassMultiplier.Economy),
          Business: Math.round(economy * sampleClassMultiplier.Business)
        }
      };
    });
    return Promise.resolve(list);
  },

  getOccupiedSeats(journey) {
    const occupied = Object.entries(sampleReserved)
      .filter(([, [reservedFrom, reservedTo]]) =>
        !(reservedTo <= journey.fromStop || journey.toStop <= reservedFrom))
      .map(([seat]) => seat);
    return Promise.resolve(occupied);
  },

  createBooking({ journey, wagon }) {
    return Promise.resolve({
      reference: `RAIL-${Math.random().toString(36).slice(2, 8).toUpperCase()}`,
      price: journey.prices[wagon.className]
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
