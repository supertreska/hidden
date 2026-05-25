# HIDDEN — Маршруты с назначением
## Run-to-destination: бег как способ добраться

Патч к существующему `index.html`. Меняет смысл продукта: пробежка теперь не "круг по району", а **бег к конкретному месту** — кофейне, скамейке у воды, парку, смотровой.

---

## ⚠️ ВАЖНО ПОНЯТЬ ПЕРЕД РАБОТОЙ

**Это не косметика, это смена концепции.**

- **Было:** маршрут = круг от точки А до точки А с длиной N км
- **Стало:** маршрут = бег к месту назначения, где есть **причина оказаться**

Маршрут теперь имеет:
- **Старт** (где пользователь сейчас)
- **Финиш** (реальное место — кофейня, скамейка, парк)
- **Цель пребывания** (выпить кофе, посидеть у воды, посмотреть закат)

Пользователь не "пробежал круг", а **"добежал до Surf Coffee и выпил флэт уайт"**. Это превращает приложение из спортивного в **lifestyle-ритуал**.

---

## ЧАСТЬ 1. СТРУКТУРА ДАННЫХ

### 1.1 Новые поля в маршруте

В каждом объекте `ROUTES[i]` добавить:

```javascript
{
  // ... существующие поля ...

  destination: {
    type: String,         // 'coffee' | 'water' | 'park' | 'view' | 'bakery' | 'bench'
    name: String,         // 'Surf Coffee Покровка' — конкретное место
    address: String,      // 'Покровка, 27' — адрес
    coords: [lat, lng],   // координаты места = конец маршрута
    icon: String,         // эмодзи или ключ для SVG: '☕' | '🌿' | '💧' | '🌅'
    activity: String,     // 'Флэт уайт и тишина' — что делать в одну фразу
    duration: String,     // '15–30 мин' — сколько обычно проводят там
    hint: String,         // 'Окно у входа — лучшее место утром'
    isOpen247: Boolean,   // парк/вода всегда открыты, кофейня — нет
    hours: String         // '08:00–22:00' для платных мест
  },

  // Заменить старое vibe на:
  intent: String,         // 'Сбежать за кофе перед работой'
                         // 'Посидеть у воды после трудного дня'
                         // 'Поймать рассвет в парке'

  // Уже есть, оставляем:
  // distance, duration, path, etc.
  // НО: distance теперь "туда" (one-way), не круг!
  distanceWay: 'one-way' | 'round-trip', // по умолчанию 'one-way'
}
```

### 1.2 Типы назначений

```javascript
const DESTINATION_TYPES = {
  coffee: {
    label: 'Кофейня',
    icon: '☕',
    color: '#C8956D',         // тёплый кофейный
    actionVerb: 'Выпить кофе',
    examples: ['Surf Coffee', 'Кооператив Чёрный', 'Камера']
  },
  water: {
    label: 'У воды',
    icon: '💧',
    color: '#7FB8D4',         // голубой воды
    actionVerb: 'Посидеть у воды',
    examples: ['Москва-река', 'Пруды Чистые', 'Канал Хамовники']
  },
  park: {
    label: 'Парк',
    icon: '🌿',
    color: '#7FC97F',         // зелёный
    actionVerb: 'Подышать в парке',
    examples: ['Парк Горького', 'Сокольники', 'Воробьёвы горы']
  },
  view: {
    label: 'Смотровая',
    icon: '🌅',
    color: '#E8AE5A',         // закатный
    actionVerb: 'Посмотреть на город',
    examples: ['Воробьёвы горы', 'Крыша Зарядья', 'Останкинская']
  },
  bakery: {
    label: 'Пекарня',
    icon: '🥐',
    color: '#D4A574',
    actionVerb: 'Съесть круассан',
    examples: ['Boulangerie', 'Хлебная лавка']
  },
  bench: {
    label: 'Тихое место',
    icon: '🪑',
    color: '#9B7FE8',
    actionVerb: 'Побыть в тишине',
    examples: ['Скамейка у Кремля', 'Двор на Покровке']
  }
};
```

### 1.3 Обновить 18 существующих маршрутов

Прогнать через AI или вручную — добавить `destination` к каждому. Примеры для существующих:

```javascript
// Маршрут 1: "Тихая набережная" →
{
  id: 1,
  title: 'Кофе на набережной',         // НОВОЕ название — про назначение
  intent: 'Сбежать за кофе и посидеть у реки',
  destination: {
    type: 'coffee',
    name: 'Surf Coffee на Кадашёвской',
    address: 'Кадашёвская наб., 14',
    coords: [55.7398, 37.6294],         // финиш маршрута
    icon: '☕',
    activity: 'Флэт уайт у окна с видом на реку',
    duration: '15–25 мин',
    hint: 'Лучшее окно — слева от входа',
    isOpen247: false,
    hours: '08:00–22:00'
  },
  distanceWay: 'one-way',
  // ... остальные поля ...
}

// Маршрут 5: "Коломенское по склону" →
{
  id: 5,
  title: 'К яблоневому саду',
  intent: 'Пробежать до старых яблонь и посидеть',
  destination: {
    type: 'park',
    name: 'Яблоневый сад в Коломенском',
    address: 'Парк Коломенское',
    coords: [55.6675, 37.6720],
    icon: '🌿',
    activity: 'Посидеть в траве, послушать тишину',
    duration: '20–40 мин',
    hint: 'Лучше всего в мае–июне, когда цветёт',
    isOpen247: true,
    hours: 'Всегда открыто'
  },
}

// Маршрут 15: "Остров огней" →
{
  id: 15,
  title: 'К Кремлю на закат',
  intent: 'Добежать к мосту и поймать закат',
  destination: {
    type: 'view',
    name: 'Парящий мост в Зарядье',
    address: 'Парк Зарядье',
    coords: [55.7510, 37.6280],
    icon: '🌅',
    activity: 'Смотреть на кремль, пока солнце садится',
    duration: '15–30 мин',
    hint: 'Приходи за 30 мин до заката',
    isOpen247: true,
    hours: 'Всегда открыто'
  },
}
```

**18 маршрутов** должны быть распределены по типам примерно так:
- 6 кофейни (Surf Coffee, Кооператив Чёрный, Камера, Skuratov, Le Pain Quotidien, etc.)
- 5 у воды (Москва-река, Чистые пруды, Патриаршие, Канал, Яуза)
- 4 парка (Горького, Сокольники, Нескучный, Коломенское)
- 2 смотровые (Воробьёвы, Зарядье)
- 1 пекарня/тихое место

---

## ЧАСТЬ 2. КАРТОЧКА МАРШРУТА — ПЕРЕПИСАТЬ

### 2.1 Bottom sheet при клике на маркер карты

**БЫЛО:**
```
Тихая набережная
«Голос в голове утихает»
[3.2 км] [25 мин] [8 м]
```

**СТАЛО:**
```
☕  Кофе на набережной
   Surf Coffee на Кадашёвской
   ─────────────────────────
   2.4 км туда                  ~20 мин бежать
   ─────────────────────────
   «Флэт уайт у окна с видом на реку»

   💡 Лучшее окно — слева от входа
   🕐 Открыто 08:00–22:00

   [Открыть маршрут →]
```

HTML:

```html
<div class="dest-sheet">
  <div class="dest-header">
    <div class="dest-icon" style="background: ${DESTINATION_TYPES[route.destination.type].color}20;">
      ${route.destination.icon}
    </div>
    <div class="dest-header-text">
      <h2 class="dest-title">${esc(route.title)}</h2>
      <div class="dest-place">${esc(route.destination.name)}</div>
    </div>
  </div>

  <div class="dest-meta">
    <div class="dest-meta-item">
      <span class="t-dot-md">${route.distanceLabel}</span>
      <span class="t-caption">${route.distanceWay === 'one-way' ? 'туда' : 'круг'}</span>
    </div>
    <div class="dest-meta-divider"></div>
    <div class="dest-meta-item">
      <span class="t-dot-md">~${route.durationLabel.split('–')[0]} мин</span>
      <span class="t-caption">бежать</span>
    </div>
  </div>

  <p class="dest-activity">«${esc(route.destination.activity)}»</p>

  ${route.destination.hint ? `
    <div class="dest-hint">
      <span class="dest-hint-icon">💡</span>
      <span>${esc(route.destination.hint)}</span>
    </div>
  ` : ''}

  <div class="dest-hours">
    <span class="dest-hours-icon">🕐</span>
    <span>${esc(route.destination.hours)}</span>
  </div>

  <button class="btn-primary" data-action="open-route-on-map" data-id="${route.id}">
    Бежать туда →
  </button>
</div>
```

CSS:

```css
.dest-sheet {
  padding: 20px;
}
.dest-header {
  display: flex;
  align-items: center;
  gap: 14px;
  margin-bottom: 18px;
}
.dest-icon {
  width: 56px;
  height: 56px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 28px;
  flex-shrink: 0;
  border: 1px solid var(--border);
}
.dest-header-text { flex: 1; min-width: 0; }
.dest-title {
  font: 700 22px/1.1 var(--font-display);
  letter-spacing: -0.02em;
  color: var(--white);
  margin-bottom: 4px;
}
.dest-place {
  font: 400 13px/1.3 var(--font-body);
  color: var(--asphalt);
}
.dest-meta {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 14px 16px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 12px;
  margin-bottom: 14px;
}
.dest-meta-item {
  display: flex;
  flex-direction: column;
  gap: 2px;
}
.dest-meta-divider {
  width: 1px;
  height: 28px;
  background: var(--border);
}
.dest-activity {
  font: italic 400 15px/1.4 var(--font-body);
  color: var(--asphalt);
  margin-bottom: 14px;
  padding: 0 4px;
}
.dest-hint, .dest-hours {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 14px;
  background: var(--breath-08);
  border: 1px solid var(--breath-15);
  border-radius: 10px;
  margin-bottom: 8px;
  font: 400 13px/1.3 var(--font-body);
  color: var(--white);
}
.dest-hint-icon, .dest-hours-icon {
  font-size: 14px;
  flex-shrink: 0;
}
.dest-sheet .btn-primary {
  margin-top: 14px;
  height: 48px;
}
```

### 2.2 Карточка в каталоге `routes`

В режиме списка/сетки маршрутов карточка выглядит так:

```html
<div class="dest-card" data-action="go" data-screen="routeDetail" data-id="${route.id}">
  <div class="dest-card-thumb" style="background: ${DESTINATION_TYPES[route.destination.type].color}15;">
    <span class="dest-card-icon">${route.destination.icon}</span>
  </div>
  <div class="dest-card-body">
    <div class="dest-card-type">${DESTINATION_TYPES[route.destination.type].label}</div>
    <div class="dest-card-title">${esc(route.title)}</div>
    <div class="dest-card-place">${esc(route.destination.name)}</div>
    <div class="dest-card-stats">
      <span>${route.distanceLabel} туда</span>
      <span class="dot">·</span>
      <span>~${route.durationLabel.split('–')[0]} мин</span>
    </div>
  </div>
</div>
```

```css
.dest-card {
  display: flex;
  gap: 14px;
  padding: 14px;
  background: var(--dark);
  border: 1px solid var(--border);
  border-radius: 14px;
  margin-bottom: 10px;
  transition: all 0.18s;
}
.dest-card:active { transform: scale(0.99); }
.dest-card-thumb {
  width: 64px;
  height: 64px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.dest-card-icon { font-size: 28px; }
.dest-card-body { flex: 1; min-width: 0; }
.dest-card-type {
  font: 600 11px/1 var(--font-body);
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: var(--breath);
  margin-bottom: 6px;
}
.dest-card-title {
  font: 600 15px/1.2 var(--font-body);
  color: var(--white);
  margin-bottom: 3px;
}
.dest-card-place {
  font: 400 13px/1.3 var(--font-body);
  color: var(--asphalt);
  margin-bottom: 6px;
}
.dest-card-stats {
  display: flex;
  align-items: center;
  gap: 6px;
  font: 500 12px/1 var(--font-body);
  color: var(--asphalt);
}
.dest-card-stats .dot { opacity: 0.5; }
```

---

## ЧАСТЬ 3. КАРТА — МАРКЕР НАЗНАЧЕНИЯ

### 3.1 На карте маршрута: 2 маркера — старт и финиш

В функции открытия маршрута на карте (`open-route-on-map`), помимо линии маршрута, добавить **2 маркера**:

```javascript
// Стартовый маркер (где сейчас пользователь)
L.marker(route.path[0], {
  icon: L.divIcon({
    html: `<div style="
      width:14px;height:14px;background:#fff;border-radius:50%;
      border:2.5px solid rgba(159,211,245,0.7);
      box-shadow:0 0 16px rgba(159,211,245,0.6);
    "></div>`,
    iconSize:[14,14], iconAnchor:[7,7], className:''
  })
}).addTo(this._map);

// МАРКЕР НАЗНАЧЕНИЯ — выделенный, с иконкой типа
const destColor = DESTINATION_TYPES[route.destination.type].color;
L.marker(route.destination.coords, {
  icon: L.divIcon({
    html: `
      <div class="dest-marker" style="--dest-color: ${destColor};">
        <div class="dest-marker-pin">
          <span>${route.destination.icon}</span>
        </div>
        <div class="dest-marker-label">${esc(route.destination.name)}</div>
      </div>
    `,
    iconSize: [180, 60],
    iconAnchor: [22, 60],
    className: 'dest-marker-wrap'
  })
}).addTo(this._map);
```

CSS для маркера назначения:

```css
.dest-marker-wrap { background: transparent; border: none; }
.dest-marker {
  position: relative;
  display: flex;
  align-items: flex-start;
  gap: 8px;
}
.dest-marker-pin {
  width: 44px; height: 44px;
  border-radius: 50%;
  background: var(--dest-color, #9FD3F5);
  border: 3px solid #fff;
  box-shadow: 0 4px 16px rgba(0,0,0,0.4),
              0 0 24px rgba(159,211,245,0.4);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 22px;
  flex-shrink: 0;
  position: relative;
}
.dest-marker-pin::after {
  content: '';
  position: absolute;
  bottom: -8px; left: 50%;
  transform: translateX(-50%);
  width: 0; height: 0;
  border-left: 8px solid transparent;
  border-right: 8px solid transparent;
  border-top: 10px solid var(--dest-color, #9FD3F5);
}
.dest-marker-label {
  background: rgba(16,16,18,0.95);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 8px 12px;
  font: 600 12px/1.2 var(--font-body);
  color: var(--white);
  white-space: nowrap;
  max-width: 130px;
  overflow: hidden;
  text-overflow: ellipsis;
  margin-top: 6px;
  backdrop-filter: blur(8px);
}
```

### 3.2 Главная карта (без открытого маршрута)

На основной карте `map` маркеры маршрутов теперь имеют **иконку назначения** вместо абстрактного "GO":

```javascript
// Маркер маршрута на карте
const destType = route.destination?.type || 'coffee';
const destColor = DESTINATION_TYPES[destType].color;
const destIcon = route.destination?.icon || '☕';

const html = isOpen
  ? `<div style="
        width:42px;height:42px;border-radius:50%;
        background:${destColor};
        border:2.5px solid #fff;
        display:flex;align-items:center;justify-content:center;
        font-size:18px;
        box-shadow:0 0 16px rgba(0,0,0,0.4), 0 0 22px ${destColor}66;
        cursor:pointer;
      ">${destIcon}</div>`
  : `<div style="
        width:42px;height:42px;border-radius:50%;
        background:rgba(34,34,40,0.92);
        border:2.5px solid rgba(159,211,245,0.4);
        display:flex;align-items:center;justify-content:center;
        font-size:18px;
        opacity:0.6;
        cursor:pointer;
      ">🔒</div>`;
```

Это даёт пользователю **читать карту визуально**: ☕ кофе, 🌿 парк, 💧 вода — сразу видно куда ведёт каждый маршрут.

---

## ЧАСТЬ 4. ФИЛЬТРЫ НА КАРТЕ — ПЕРЕОСМЫСЛИТЬ

Старые фильтры по эмоциям (`Не хочу думать`, `Выдохнуть`) — заменить на фильтры **по типу назначения**:

```javascript
const FILTERS = [
  { id: 'all',    label: 'Все' },
  { id: 'coffee', label: '☕ Кофейни',  fn: r => r.destination?.type === 'coffee' },
  { id: 'water',  label: '💧 У воды',   fn: r => r.destination?.type === 'water' },
  { id: 'park',   label: '🌿 Парки',    fn: r => r.destination?.type === 'park' },
  { id: 'view',   label: '🌅 Виды',     fn: r => r.destination?.type === 'view' },
  { id: 'short',  label: 'До 3 км',    fn: r => parseFloat(r.distance) < 3 }
];
```

Это **сразу понятная навигация**: пользователь думает «хочу к воде» → жмёт фильтр → видит все маршруты к воде.

---

## ЧАСТЬ 5. AI-ГЕНЕРАЦИЯ — ПЕРЕДЕЛАТЬ

### 5.1 Экран `generate` — переписать вопросы

**БЫЛО:**
- Какой длины? Какой вайб? Откуда стартуем?

**СТАЛО:**
- Куда хочешь добежать?
- Откуда стартуем?
- Сколько времени готов потратить (бег + время там)?

```javascript
Screens.generate = (s) => {
  const params = s.genParams || {};
  return `
    <div class="screen generate-screen">
      <div class="screen-header">
        <button data-action="go" data-screen="map" class="back-btn">✕</button>
        <h1 class="screen-title">Куда сегодня?</h1>
      </div>

      <div class="gen-section">
        <div class="gen-label">К чему хочешь добежать</div>
        <div class="gen-dest-grid">
          ${Object.entries(DESTINATION_TYPES).map(([key, dt]) => `
            <button class="gen-dest ${params.destType === key ? 'selected' : ''}"
                    data-action="gen-set" data-key="destType" data-value="${key}">
              <span class="gen-dest-icon" style="background: ${dt.color}20;">${dt.icon}</span>
              <span class="gen-dest-label">${dt.label}</span>
            </button>
          `).join('')}
        </div>
      </div>

      <div class="gen-section">
        <div class="gen-label">Откуда стартуем</div>
        <div class="gen-row">
          <button class="gen-chip ${params.start === 'here' ? 'selected' : ''}"
                  data-action="gen-set" data-key="start" data-value="here">
            📍 Где я сейчас
          </button>
          <button class="gen-chip ${params.start === 'home' ? 'selected' : ''}"
                  data-action="gen-set" data-key="start" data-value="home">
            🏠 От дома
          </button>
        </div>
      </div>

      <div class="gen-section">
        <div class="gen-label">Сколько времени всего</div>
        <div class="gen-row">
          ${[
            { v: '30', label: '30 мин', hint: 'быстрый кофе' },
            { v: '60', label: '1 час',  hint: 'посидеть' },
            { v: '90', label: '1.5 ч',  hint: 'не торопясь' }
          ].map(o => `
            <button class="gen-time ${params.totalTime === o.v ? 'selected' : ''}"
                    data-action="gen-set" data-key="totalTime" data-value="${o.v}">
              <div class="gen-time-label">${o.label}</div>
              <div class="gen-time-hint">${o.hint}</div>
            </button>
          `).join('')}
        </div>
      </div>

      <div class="gen-footer">
        ${(Auth.isGuest)
          ? `<button class="btn-primary" data-action="go" data-screen="auth" data-reason="ai_generate" data-back="generate">Войти, чтобы создать</button>`
          : `<button class="btn-primary" data-action="gen-go"
                     ${!params.destType || !params.start || !params.totalTime ? 'disabled' : ''}>
              Создать маршрут →
            </button>`
        }
        <div class="gen-limit">
          ${Auth.user?.isPro ? 'Безлимит для Pro' : `Осталось ${getGenerationsLeft()} из 2 в этом месяце`}
        </div>
      </div>
    </div>
  `;
};
```

CSS:

```css
.gen-dest-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 10px;
}
.gen-dest {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 14px 8px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 14px;
  transition: all 0.18s;
}
.gen-dest:active { transform: scale(0.97); }
.gen-dest.selected {
  background: var(--breath-15);
  border-color: var(--breath-40);
}
.gen-dest-icon {
  width: 44px; height: 44px;
  border-radius: 14px;
  display: flex; align-items: center; justify-content: center;
  font-size: 22px;
}
.gen-dest-label {
  font: 500 12px/1 var(--font-body);
  color: var(--white);
}
.gen-time {
  flex: 1;
  padding: 14px 10px;
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: 12px;
  text-align: center;
}
.gen-time.selected {
  background: var(--breath-15);
  border-color: var(--breath-40);
}
.gen-time-label {
  font: 600 14px/1 var(--font-body);
  color: var(--white);
  margin-bottom: 4px;
}
.gen-time-hint {
  font: 400 11px/1 var(--font-body);
  color: var(--asphalt);
}
```

### 5.2 Логика генерации — найти реальное место

AI-генерация теперь работает в **3 шага**:

```javascript
async function generateRoute(params) {
  await delay(800);

  // Шаг 1: определить дистанцию из общего времени
  // 30 мин = ~15 мин бежать + 15 в кафе = ~2 км
  // 60 мин = ~25 мин бежать + 35 в кафе = ~3.5 км
  // 90 мин = ~35 мин бежать + 55 в кафе = ~5 км
  const distanceMap = { '30': 2.0, '60': 3.5, '90': 5.0 };
  const targetKm = distanceMap[params.totalTime] || 3;

  // Шаг 2: найти реальное место назначения нужного типа в радиусе targetKm
  const startCoords = params.start === 'here'
    ? App.state.userLocation?.coords || [55.7558, 37.6176]
    : App.state.prefs?.homeCoords || [55.7558, 37.6176];

  const destination = await findDestination(params.destType, startCoords, targetKm);

  // Шаг 3: построить маршрут через GraphHopper
  const realPath = await Routing.getRoute([startCoords, destination.coords]);

  const distanceKm = calcPathDistance(realPath);
  const durationMin = Math.round(distanceKm * 8);

  return {
    id: 'ai-' + Date.now(),
    title: `${DESTINATION_TYPES[params.destType].actionVerb} в ${destination.shortName}`,
    intent: destination.intent,
    destination: destination,
    distance: distanceKm.toFixed(1),
    distanceLabel: `${distanceKm.toFixed(1)} км`,
    duration: `${durationMin}`,
    durationLabel: `${durationMin}`,
    distanceWay: 'one-way',
    path: realPath,
    center: realPath[Math.floor(realPath.length / 2)],
    aiGenerated: true,
    generatedAt: new Date().toISOString()
  };
}
```

### 5.3 Поиск реального места — `findDestination`

Для MVP можно использовать **захардкоженный список** хороших мест в Москве по каждому типу:

```javascript
const KNOWN_DESTINATIONS = {
  coffee: [
    { name: 'Surf Coffee на Покровке', address: 'Покровка, 27', coords: [55.7605, 37.6485], intent: 'Утренний флэт уайт', hint: 'Лучше всего до 10 утра' },
    { name: 'Кооператив Чёрный', address: 'Большая Лубянка, 24', coords: [55.7642, 37.6285], intent: 'Спешелти кофе и тишина', hint: 'Окно с видом на церковь' },
    { name: 'Camera Obscura', address: 'Покровка, 17', coords: [55.7596, 37.6470], intent: 'Кофе и хороший wifi', hint: 'Идеально для удалёнки' },
    { name: 'Skuratov на Маросейке', address: 'Маросейка, 10', coords: [55.7580, 37.6390], intent: 'Привычный ритуал', hint: 'Открыто с 7 утра' },
    { name: 'Surf Coffee на Кадашёвской', address: 'Кадашёвская наб., 14', coords: [55.7398, 37.6294], intent: 'Кофе у реки', hint: 'Лучшее окно — слева' },
    { name: 'Coffeemania в Камергерском', address: 'Камергерский пер., 6', coords: [55.7619, 37.6128], intent: 'Завтрак в центре', hint: 'Веранда летом' }
  ],
  water: [
    { name: 'Кадашёвская набережная', address: 'Москва-река', coords: [55.7395, 37.6280], intent: 'Посидеть у воды', hint: 'Скамейки у воды' },
    { name: 'Патриаршие пруды', address: 'Малая Бронная', coords: [55.7641, 37.5919], intent: 'Тишина в центре', hint: 'Лебеди и тишина' },
    { name: 'Чистые пруды', address: 'Бульвар', coords: [55.7635, 37.6390], intent: 'Прогулка вокруг', hint: 'Скамейки у воды' },
    { name: 'Берег Яузы', address: 'Лефортово', coords: [55.7600, 37.7000], intent: 'Тихий берег', hint: 'Почти никого' },
    { name: 'Канал у Хамовников', address: 'Хамовники', coords: [55.7280, 37.5790], intent: 'Зеленый берег', hint: 'Утки и тишина' }
  ],
  park: [
    { name: 'Парк Горького у входа', address: 'Крымский Вал', coords: [55.7303, 37.6037], intent: 'Активный парк', hint: 'Много кафе внутри' },
    { name: 'Нескучный сад', address: 'Ленинский проспект', coords: [55.7200, 37.5980], intent: 'Тихая часть парка', hint: 'Беседки и тропинки' },
    { name: 'Сокольники у фонтана', address: 'Сокольнический Вал', coords: [55.7900, 37.6800], intent: 'Большой парк', hint: 'Розарий летом' },
    { name: 'Аптекарский огород', address: 'Проспект Мира', coords: [55.7790, 37.6359], intent: 'Ботанический сад', hint: 'Платно, но красиво' },
    { name: 'Парк Зарядье', address: 'Варварка', coords: [55.7515, 37.6296], intent: 'Современный парк', hint: 'Парящий мост в конце' }
  ],
  view: [
    { name: 'Смотровая Воробьёвых гор', address: 'Университетская пл.', coords: [55.7100, 37.5430], intent: 'Вид на Москву', hint: 'Закат — лучшее время' },
    { name: 'Парящий мост Зарядья', address: 'Зарядье', coords: [55.7510, 37.6280], intent: 'Вид на Кремль', hint: 'За 30 мин до заката' },
    { name: 'Крыша Mercury', address: 'Москва-Сити', coords: [55.7490, 37.5390], intent: 'Город сверху', hint: 'Платно' }
  ],
  bakery: [
    { name: 'Boulangerie', address: 'Покровка, 1', coords: [55.7587, 37.6358], intent: 'Круассан и кофе', hint: 'Утром свежие' },
    { name: 'Хлеб насущный', address: 'Маросейка', coords: [55.7580, 37.6390], intent: 'Простая выпечка', hint: 'Сэндвичи на вынос' }
  ],
  bench: [
    { name: 'Скамейка у Меньшиковой башни', address: 'Архангельский пер.', coords: [55.7617, 37.6404], intent: 'Тишина в центре', hint: 'Мало кто знает' },
    { name: 'Двор на Чистых', address: 'Чистые пруды', coords: [55.7635, 37.6390], intent: 'Спрятаться от города', hint: 'Зеленый двор' }
  ]
};

async function findDestination(destType, startCoords, targetKm) {
  const candidates = KNOWN_DESTINATIONS[destType] || KNOWN_DESTINATIONS.coffee;

  // Считаем расстояние до каждой точки
  const scored = candidates.map(d => ({
    ...d,
    distKm: haversineDistance(startCoords[0], startCoords[1], d.coords[0], d.coords[1]) / 1000
  }));

  // Сортируем по близости к targetKm
  scored.sort((a, b) => Math.abs(a.distKm - targetKm) - Math.abs(b.distKm - targetKm));

  // Берём топ-3 и выбираем случайно (чтобы при повторе не было одинаково)
  const top = scored.slice(0, 3);
  const chosen = top[Math.floor(Math.random() * top.length)];

  return {
    type: destType,
    name: chosen.name,
    shortName: chosen.name.split(' на ')[0].split(' у ')[0].split(' в ')[0],
    address: chosen.address,
    coords: chosen.coords,
    icon: DESTINATION_TYPES[destType].icon,
    activity: chosen.intent,
    duration: '15–30 мин',
    hint: chosen.hint,
    isOpen247: ['water', 'park', 'view', 'bench'].includes(destType),
    hours: ['water', 'park', 'view', 'bench'].includes(destType) ? 'Всегда открыто' : '08:00–22:00'
  };
}
```

**Важно:** для production-версии нужен реальный поиск через **Google Places API** или **Foursquare** — захардкоженный список нужен только для MVP. Это решит проблему генерации в любом районе.

---

## ЧАСТЬ 6. POST-RUN РИТУАЛ — ОБНОВИТЬ

После пробежки добавить шаг про назначение:

```
Шаг 1/3 — Как сейчас?
[эмодзи настроения]

Шаг 2/3 — Что там было? (НОВЫЙ ШАГ для маршрутов с destination)
☕ Surf Coffee на Покровке
  ○ Заказал что планировал
  ○ Что-то другое
  ○ Просто посидел
  ○ Не зашёл
[пропустить]

Шаг 3/3 — Заметил?
[однострочное поле]
```

Это даёт **уникальные данные** для аналитики: какие места реально посещают, конвертится ли пробежка в "посидеть".

В коде добавить в state ритуала:
```javascript
postRunDestination: {
  visited: 'planned' | 'different' | 'just_sat' | 'skipped'
}
```

И в Diary показывать рядом с пробежкой иконку места: «☕ Surf Coffee → ✓ зашёл».

---

## ЧАСТЬ 7. КАРТОЧКА "СЕГОДНЯ" НА ГЛАВНОЙ

Переписать так чтобы фокус был на **месте**, не на маршруте:

```html
<div class="today-card">
  <div class="today-meta-top">
    <span class="today-label">СЕГОДНЯ</span>
    <span class="today-time">~${route.durationLabel.split('–')[0]} мин</span>
  </div>

  <div class="today-dest">
    <div class="today-dest-icon" style="background: ${DESTINATION_TYPES[route.destination.type].color}20;">
      ${route.destination.icon}
    </div>
    <div class="today-dest-text">
      <div class="today-action">${DESTINATION_TYPES[route.destination.type].actionVerb}</div>
      <div class="today-place">${esc(route.destination.name)}</div>
    </div>
  </div>

  <div class="today-intent">«${esc(route.destination.activity)}»</div>

  <div class="today-actions">
    <button class="btn-secondary" data-action="go" data-screen="routeDetail" data-id="${route.id}">
      Подробнее
    </button>
    <button class="btn-primary" data-action="start-route" data-id="${route.id}">
      Бежать →
    </button>
  </div>
</div>
```

```css
.today-dest {
  display: flex;
  align-items: center;
  gap: 12px;
  margin: 12px 0 10px;
}
.today-dest-icon {
  width: 44px; height: 44px;
  border-radius: 12px;
  display: flex; align-items: center; justify-content: center;
  font-size: 22px;
  flex-shrink: 0;
  border: 1px solid var(--border);
}
.today-action {
  font: 700 18px/1.1 var(--font-display);
  color: var(--white);
}
.today-place {
  font: 400 13px/1.2 var(--font-body);
  color: var(--asphalt);
  margin-top: 2px;
}
.today-intent {
  font: italic 400 13px/1.3 var(--font-body);
  color: var(--asphalt);
  margin-bottom: 12px;
}
.today-time {
  font: 500 12px/1 var(--font-body);
  color: var(--breath);
}
```

---

## ЧАСТЬ 8. ТЕКСТЫ — ГЛОБАЛЬНАЯ ЗАМЕНА

**Везде** в копирайте:
- «Маршрут» → «Бег до …» (где это уместно)
- «Пробежать» → «Добежать»
- «Открыть маршрут» → «Бежать туда» / «Открыть путь»
- «Дистанция» → «Туда» / «До места»
- «Время» → «Бежать примерно»

Примеры:
- «Открыть карту маршрута» → **«Показать путь»**
- «Начать пробежку» → **«Бежать туда →»**
- «Я пробежал этот маршрут» → **«Я добежал»**
- «Маршруты Москвы» → **«Куда добежать в Москве»**
- «Каталог» → **«Места»**

---

## ЧАСТЬ 9. CHECKLIST

- [ ] Все 18 маршрутов имеют `destination` с реальными местами Москвы
- [ ] `DESTINATION_TYPES` константа с 6 типами
- [ ] Маркеры на карте показывают иконку типа (☕🌿💧🌅) вместо абстрактных кружков
- [ ] Bottom sheet показывает место как главное (имя + адрес + что там делать)
- [ ] Карточка маршрута начинается с типа места и названия
- [ ] Карта маршрута имеет 2 маркера: старт + крупный финиш с иконкой и подписью
- [ ] Фильтры переделаны на типы назначения
- [ ] AI генерация спрашивает "Куда?" → "Откуда?" → "Сколько времени всего?"
- [ ] `findDestination` использует `KNOWN_DESTINATIONS` для MVP
- [ ] `KNOWN_DESTINATIONS` содержит минимум по 3-6 мест каждого типа
- [ ] Post-run ритуал имеет шаг "Что там было?" для маршрутов с destination
- [ ] Карточка "Сегодня" фокусируется на месте, не на дистанции
- [ ] Тексты переписаны: "бежать туда", "добежать до", "куда"
- [ ] Существующая логика (auth, прогресс, дневник) не сломана

---

## ЧАСТЬ 10. ЧТО НЕ ЛОМАТЬ

- ❌ Существующую архитектуру App, Screens
- ❌ Supabase интеграцию
- ❌ Онбординг (но добавить вопрос "К чему чаще всего тебя тянет?" с типами назначения — опционально)
- ❌ GraphHopper routing (он остаётся, просто теперь маршруты one-way)
- ❌ Аналитику событий — наоборот, добавить:
  - `destination_visited` — пользователь отметил что был в месте
  - `destination_skipped` — пробежал, но не зашёл
  - `destination_type_preference` — какой тип выбирает чаще

---

## ИДЕЯ НА БУДУЩЕЕ (не для этого спринта)

- **Партнёрства с кофейнями**: за пробежку до Surf — скидка 10%
- **Сезонные места**: летом — парки и набережные, зимой — крытые кофейни
- **Коллекции**: «10 кофеен Москвы», «Все парки в радиусе 5км»
- **Sharing**: «Я только что добежал до X. Присоединись завтра»

Это даёт **реальную монетизацию** через партнёрку и **socially shareable moments**.

---

*Этот патч превращает Hidden из "приложения для пробежек" в "приложение для походов за кофе через бег". Спорт становится способом, не целью. Это уникальное позиционирование — никто из конкурентов так не делает.*
