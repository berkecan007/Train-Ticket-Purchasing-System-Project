/*
  Tren bileti rezervasyon sitesi (arayüz).

  Veriler api.js üzerinden gelir (sunucudan veya örnek veriden).
  Bu dosya sadece ekranları ve kullanıcı etkileşimini yönetir.

  Bölümler:
    1. Sabitler (vagonlar)
    2. Uygulamanın durumu ve yardımcı fonksiyonlar
    3. Sayfa açılışı
    4. Sefer arama ve listeleme
    5. Vagon seçimi
    6. Koltuk seçimi
    7. Yolcu bilgileri, özet ve onay
    8. Ekranlar arası geçiş
*/

/* ---------- 1. Sabitler ---------- */

// Veritabanındaki vagon düzeniyle aynı: 1. vagon Business, 2-4. vagonlar Economy.
// wagonNo: veritabanındaki wagon_no, className: fiyat sınıfı
const wagons = [
  { id: 'Business 1', wagonNo: 1, className: 'Business', rows: 5, letters: ['A', 'B'],
    features: '10 seats · Wider seating · Minibar service' },
  { id: 'Economy 1', wagonNo: 2, className: 'Economy', rows: 10, letters: ['A', 'B', 'C', 'D'],
    features: '40 seats · Standard seating' },
  { id: 'Economy 2', wagonNo: 3, className: 'Economy', rows: 10, letters: ['A', 'B', 'C', 'D'],
    features: '40 seats · Standard seating' },
  { id: 'Economy 3', wagonNo: 4, className: 'Economy', rows: 10, letters: ['A', 'B', 'C', 'D'],
    features: '40 seats · Standard seating' }
];

/* ---------- 2. Durum ve yardımcı fonksiyonlar ---------- */

let stations = []; // [{ id: 1, name: 'Gaziantep' }, ...] (açılışta yüklenir)

// Kullanıcının o ana kadar yaptığı seçimler burada tutulur.
// origin ve destination istasyon numaralarıdır (1-12).
const state = {
  origin: null,
  destination: null,
  date: '',
  journey: null,
  journeys: null,
  wagon: null,
  seat: null,
  passenger: null,
  reference: null,
  price: null
};

// document.getElementById için kısaltma
const $ = id => document.getElementById(id);

const money = value => `${Math.round(value).toLocaleString('en-US')} TL`;

const stationName = id => stations.find(station => station.id === Number(id)).name;

const routeText = () => `${stationName(state.origin)} → ${stationName(state.destination)}`;

// Seçili sefer ve vagon sınıfına göre bilet fiyatı (fiyatı sunucu hesaplar, site sadece gösterir)
function ticketPrice() {
  return state.journey.prices[state.wagon.className];
}

// Varış saati yazısı. Backend henüz göndermiyorsa null gelir.
function arrivalText(journey) {
  if (!journey.arrive) return 'Not available yet';
  return journey.arrive + (journey.nextDay ? ' (+1)' : '');
}

// Kartın ortasındaki kısa bilgi: süre varsa süre, yoksa mesafe
function tripInfoText(journey) {
  if (journey.duration) return journey.duration;
  return journey.distanceKm ? `${Math.round(journey.distanceKm)} km` : 'Direct';
}

// Bugünün tarihi, YYYY-AA-GG biçiminde (yerel saate göre)
function todayText() {
  const now = new Date();
  const local = new Date(now.getTime() - now.getTimezoneOffset() * 60000);
  return local.toISOString().slice(0, 10);
}

// Kullanıcının yazdığı metnin HTML olarak çalışmasını engeller
function escapeHTML(value) {
  const symbols = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
  return String(value).replace(/[&<>"']/g, char => symbols[char]);
}

// Özet ve onay ekranındaki tek satır
function row(label, value) {
  return `<div class="summary-row"><span>${escapeHTML(label)}</span><strong>${escapeHTML(value)}</strong></div>`;
}

// Ekranın altında kısa süreli bilgi mesajı
function toast(message) {
  $('toast').textContent = message;
  $('toast').classList.add('show');
  setTimeout(() => $('toast').classList.remove('show'), 2200);
}

/* ---------- 3. Sayfa açılışı ---------- */

async function init() {
  $('travelDate').min = todayText();
  $('travelDate').value = todayText();

  $('searchForm').addEventListener('submit', searchJourneys);
  $('swapStations').addEventListener('click', swapStations);
  $('passengerForm').addEventListener('submit', submitPassenger);
  $('toSeats').addEventListener('click', () => showScreen('seats'));
  $('toPassenger').addEventListener('click', () => showScreen('passenger'));
  $('confirmBooking').addEventListener('click', confirmBooking);
  $('copyReference').addEventListener('click', copyReference);
  $('restartTop').addEventListener('click', resetApp);
  $('newSearch').addEventListener('click', resetApp);

  // Geri butonları: data-go hangi ekrana dönüleceğini söyler
  document.querySelectorAll('[data-go]').forEach(button => {
    button.addEventListener('click', () => showScreen(button.dataset.go));
  });

  // İstasyonları sunucudan (veya örnek veriden) alıp iki açılır listeye ekle
  try {
    stations = await api.getStations();
  } catch (error) {
    $('searchError').textContent = error.message;
    return;
  }
  ['origin', 'destination'].forEach(id => {
    stations.forEach(station => {
      const option = document.createElement('option');
      option.value = station.id;
      option.textContent = station.name;
      $(id).append(option);
    });
  });
}

// Kalkış ve varış istasyonlarının yerini değiştirir (dönüş yönü için)
function swapStations() {
  const origin = $('origin').value;
  $('origin').value = $('destination').value;
  $('destination').value = origin;
}

/* ---------- 4. Sefer arama ve listeleme ---------- */

async function searchJourneys(event) {
  event?.preventDefault(); // sayfanın yenilenmesini engeller
  $('searchError').textContent = '';

  const origin = $('origin').value;
  const destination = $('destination').value;
  const date = $('travelDate').value;

  let error = '';
  if (!origin || !destination || !date) {
    error = 'Please select a departure station, arrival station and travel date.';
  } else if (origin === destination) {
    error = 'Departure and arrival stations must be different.';
  } else if (date < todayText()) {
    error = 'The travel date cannot be in the past.';
  }

  if (error) {
    $('searchError').textContent = error;
    return;
  }

  state.origin = Number(origin);
  state.destination = Number(destination);
  state.date = date;
  state.journey = null;
  state.wagon = null;
  state.seat = null;

  try {
    state.journeys = await api.searchJourneys(state.origin, state.destination, date);
  } catch (searchError) {
    $('searchError').textContent = searchError.message;
    return;
  }

  renderJourneys();
  showScreen('results');
}

function renderJourneys() {
  $('resultsRoute').textContent = routeText();
  $('resultsDate').textContent = new Date(`${state.date}T12:00:00`).toLocaleDateString('en-GB', {
    weekday: 'long', day: 'numeric', month: 'long', year: 'numeric'
  });

  if (state.journeys.length === 0) {
    $('journeyList').innerHTML = '<p class="muted">No trains were found for this route and date. Please try another date.</p>';
    return;
  }

  $('journeyList').innerHTML = state.journeys.map((journey, index) => `
      <article class="journey-card">
        <div>
          <div class="journey-time">${journey.depart}</div>
          <div class="journey-station">${escapeHTML(stationName(state.origin))}</div>
        </div>
        <div class="journey-route">
          <span>${tripInfoText(journey)} · ${escapeHTML(journey.name)}</span>
          <div class="line"></div>
          <span>${journey.arrive ? `Arrives ${arrivalText(journey)}` : 'Arrival time to be announced'} · Direct service</span>
        </div>
        <div class="journey-price">
          ${money(Math.min(...Object.values(journey.prices)))}<small>per passenger · from</small>
          <button class="primary-button" data-journey="${index}" type="button">Select →</button>
        </div>
      </article>`).join('');

  document.querySelectorAll('[data-journey]').forEach(button => {
    button.addEventListener('click', () => selectJourney(Number(button.dataset.journey)));
  });
}

function selectJourney(index) {
  state.journey = state.journeys[index];
  state.wagon = null;
  state.seat = null;
  renderWagons();
  showScreen('wagon');
}

/* ---------- 5. Vagon seçimi ---------- */

function renderWagons() {
  // Seferde fiyatı olmayan (satışta olmayan) sınıflar gösterilmez
  const shown = wagons
    .map((wagon, index) => ({ wagon, index }))
    .filter(({ wagon }) => state.journey.prices[wagon.className] !== undefined);

  $('wagonList').innerHTML = shown.map(({ wagon, index }) => `
    <article class="wagon-card" data-wagon="${index}" tabindex="0" role="button" aria-pressed="false">
      <span class="wagon-label">${wagon.className.toUpperCase()}</span>
      <span class="wagon-check">○</span>
      <h3>${wagon.id}</h3>
      <p>${wagon.features}</p>
      <div class="wagon-price">${money(state.journey.prices[wagon.className])} <small>/ passenger</small></div>
    </article>`).join('');

  document.querySelectorAll('[data-wagon]').forEach(card => {
    card.addEventListener('click', () => selectWagon(card));
    // Klavyeyle de seçilebilsin (Enter veya boşluk)
    card.addEventListener('keydown', event => {
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault();
        selectWagon(card);
      }
    });
  });

  $('toSeats').disabled = true;
}

function selectWagon(selectedCard) {
  document.querySelectorAll('[data-wagon]').forEach(card => {
    const isSelected = card === selectedCard;
    card.classList.toggle('selected', isSelected);
    card.setAttribute('aria-pressed', String(isSelected));
    card.querySelector('.wagon-check').textContent = isSelected ? '✓' : '○';
  });

  const wagon = wagons[Number(selectedCard.dataset.wagon)];
  if (state.wagon !== wagon) state.seat = null; // vagon değiştiyse koltuk sıfırlanır
  state.wagon = wagon;
  $('toSeats').disabled = false;
}

/* ---------- 6. Koltuk seçimi ---------- */

async function renderSeats() {
  const wagon = state.wagon;
  $('seatRoute').textContent = `${routeText()} · ${wagon.id}`;
  $('seatGrid').classList.toggle('business', wagon.className === 'Business');
  $('seatGrid').innerHTML = '';

  // Bu yolculuk için dolu koltukları al
  let occupied = [];
  try {
    occupied = await api.getOccupiedSeats(state.journey, wagon.wagonNo);
  } catch (error) {
    toast(error.message);
  }

  let html = '';
  for (let number = 1; number <= wagon.rows; number++) {
    for (const letter of wagon.letters) {
      const seat = `${number}${letter}`;
      if (occupied.includes(seat)) {
        html += `<button type="button" class="seat occupied" data-seat="${seat}" disabled
          aria-label="Seat ${seat} occupied for this segment">${seat}</button>`;
      } else {
        html += `<button type="button" class="seat" data-seat="${seat}"
          aria-label="Select seat ${seat}">${seat}</button>`;
      }
    }
  }
  $('seatGrid').innerHTML = html;

  document.querySelectorAll('[data-seat]:not(:disabled)').forEach(button => {
    button.addEventListener('click', () => {
      // Aynı koltuğa tekrar basılırsa seçim kalkar
      state.seat = state.seat === button.dataset.seat ? null : button.dataset.seat;
      showSelectedSeat();
    });
  });

  // Seçili koltuk artık doluysa (başkası almışsa) seçimi kaldır
  if (occupied.includes(state.seat)) state.seat = null;

  $('segmentExplanation').textContent =
    api.segmentNote(stationName(state.origin), stationName(state.destination));

  showSelectedSeat(); // geri dönüldüğünde önceki seçim korunur
}

function showSelectedSeat() {
  document.querySelectorAll('[data-seat]').forEach(button => {
    const isSelected = button.dataset.seat === state.seat;
    button.classList.toggle('selected', isSelected);
    button.setAttribute('aria-pressed', String(isSelected));
  });

  $('selectedSeatLabel').textContent = state.seat ? `Seat ${state.seat}` : 'No seat selected';
  $('seatFareLabel').textContent = state.seat
    ? `${money(ticketPrice())} · estimated fare`
    : 'Select an available seat to continue.';
  $('toPassenger').disabled = !state.seat;
}

/* ---------- 7. Yolcu bilgileri, özet ve onay ---------- */

function submitPassenger(event) {
  event.preventDefault();
  $('passengerError').textContent = '';

  const first = $('firstName').value.trim();
  const last = $('lastName').value.trim();
  const email = $('email').value.trim();
  const phone = $('phone').value.trim();

  const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/; // metin@metin.uzantı
  const phonePattern = /^\+?[\d\s()-]+$/; // rakam, boşluk, parantez, tire
  const digitCount = phone.replace(/\D/g, '').length;

  let error = '';
  if (!first || !last || !email || !phone) {
    error = 'Please complete all passenger fields.';
  } else if (!emailPattern.test(email)) {
    error = 'Please enter a valid email address.';
  } else if (!phonePattern.test(phone) || digitCount < 10) {
    error = 'Please enter a valid phone number.';
  }

  if (error) {
    $('passengerError').textContent = error;
    return;
  }

  state.passenger = { name: `${first} ${last}`, email, phone };
  renderSummary();
  showScreen('summary');
}

function renderSummary() {
  $('summaryContent').innerHTML = `
    <div class="summary-block">
      <h3>Journey details</h3>
      ${row('Route', routeText())}
      ${row('Date', state.date)}
      ${row('Train', state.journey.name)}
      ${row('Departure', state.journey.depart)}
      ${row('Arrival', arrivalText(state.journey))}
      ${row(state.journey.duration ? 'Duration' : 'Distance', tripInfoText(state.journey))}
    </div>
    <div class="summary-block">
      <h3>Passenger & seat</h3>
      ${row('Passenger', state.passenger.name)}
      ${row('Email', state.passenger.email)}
      ${row('Phone', state.passenger.phone)}
      ${row('Wagon', state.wagon.id)}
      ${row('Seat', state.seat)}
    </div>
    <div class="summary-block total-block">
      <h3>Fare summary</h3>
      <div class="muted">One passenger</div>
      <div class="total-price">${money(ticketPrice())}</div>
      <div class="muted">No payment will be collected.</div>
    </div>`;
}

async function confirmBooking() {
  $('confirmBooking').disabled = true; // çift tıklamayla iki bilet alınmasın

  try {
    const result = await api.createBooking({
      journey: state.journey,
      wagon: state.wagon,
      seat: state.seat,
      passenger: state.passenger
    });
    state.reference = result.reference;
    state.price = result.price; // kesin fiyatı sunucu söyler
  } catch (error) {
    toast(error.message);
    $('confirmBooking').disabled = false;

    if (error.code === 'PRICE_CHANGED') {
      await searchJourneys();
      return;
    }

    // Örneğin koltuk bu arada başkası tarafından alındıysa
    state.seat = null;
    showScreen('seats');
    return;
  }

  $('confirmBooking').disabled = false;
  $('bookingReference').textContent = state.reference;
  $('confirmationDetails').innerHTML = `
    <div class="summary-block">
      ${row('Passenger', state.passenger.name)}
      ${row('Journey', routeText())}
      ${row('Wagon / seat', `${state.wagon.id} / ${state.seat}`)}
      ${row('Fare', money(state.price))}
    </div>`;
  showScreen('confirmation');
}

async function copyReference() {
  try {
    await navigator.clipboard.writeText(state.reference);
    toast('Reference copied.');
  } catch {
    toast(`Reference: ${state.reference}`);
  }
}

/* ---------- 8. Ekranlar arası geçiş ---------- */

function showScreen(name) {
  // Önce tüm ekranları gizle, sonra istenen ekranı göster
  document.querySelectorAll('.screen, .confirmation-screen').forEach(section => {
    section.hidden = true;
    section.classList.remove('active');
  });
  const target = $(`screen-${name}`);
  target.hidden = false;
  target.classList.add('active');

  // Üstteki adım göstergesini güncelle
  const order = ['search', 'results', 'wagon', 'seats', 'passenger', 'summary', 'confirmation'];
  const activeIndex = order.indexOf(name);
  document.querySelectorAll('[data-step-indicator]').forEach((step, index) => {
    step.classList.toggle('active', step.dataset.stepIndicator === name);
    step.classList.toggle('done', activeIndex > index);
  });

  if (name === 'seats') renderSeats();
  window.scrollTo({ top: 0, behavior: 'smooth' });
}

function resetApp() {
  Object.keys(state).forEach(key => (state[key] = null));
  $('searchForm').reset();
  $('passengerForm').reset();
  $('travelDate').value = todayText();
  $('searchError').textContent = '';
  $('passengerError').textContent = '';
  showScreen('search');
}

document.addEventListener('DOMContentLoaded', init);
