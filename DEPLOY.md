# Деплой Hidden на Cloudflare Pages

5 минут на деплой + 5 минут на настройку Supabase. Всё бесплатно, навсегда.

---

## Часть 1. Cloudflare Pages — задеплоить статику

### Шаг 1. Зарегистрироваться

1. Открой https://dash.cloudflare.com/sign-up
2. Введи email + пароль → подтверди почту

### Шаг 2. Создать Pages-проект

1. В дашборде сайдбар → **Compute → Workers & Pages**
2. Если кнопка `+ Create` не видна — разверни окно браузера на полный экран
3. Жми **+ Create** (обычно справа сверху)
4. Выбери **Pages** → **Upload assets** (важно: не «Connect to Git», а именно «Direct Upload»)
5. **Project name**: `hidden` (или любое — это попадёт в URL)
6. Drag & drop **всю папку** `H2 MVP files/` целиком (или нажми Browse и выбери папку)
7. Дождись загрузки (~30 секунд)
8. **Deploy site**

Через 30-60 секунд получишь URL вида `https://hidden.pages.dev`. Запиши его — он понадобится в Supabase.

### Шаг 3. Проверить деплой

Открой `https://hidden.pages.dev` в браузере:
- Должен загрузиться welcome-экран с иконкой и текстом «Тихий компаньон для выхода на пробежку»
- Жми **Продолжить без аккаунта** → должна открыться карта с маркерами маршрутов

Если что-то не так — F12 → Console, пришли скриншот с ошибкой.

---

## Часть 2. Supabase — настроить под production-домен

Только после получения URL `https://hidden.pages.dev` (или своего).

### Шаг 1. Применить SQL-схему (если ещё не делал)

1. https://supabase.com/dashboard/project/cyfpmdelhdlkiqygwrzu/sql
2. **New query** → вставь содержимое `SUPABASE_SCHEMA.sql` → **Run**
3. Должно быть «Success. No rows returned.»

Проверка в **Table Editor** — должны быть таблицы `profiles`, `user_prefs`, `runs`, `saved_routes`, `events`.

### Шаг 2. URL Configuration

1. **Authentication → URL Configuration**
2. **Site URL**: `https://hidden.pages.dev` (твой URL из Cloudflare)
3. **Redirect URLs** (добавь все нужные):
   ```
   https://hidden.pages.dev/**
   http://localhost:8000/**
   ```
4. **Save changes**

### Шаг 3. Confirm email

**Authentication → Providers → Email → Confirm email**:

- Если хочешь **защиту от фейк-регистраций** (рекомендую для прода): включи **ON**
- Если хочешь **быстро тестировать без писем**: оставь **OFF**

Сохрани.

### Шаг 4. (опционально) Свой SMTP для писем

На free-tier Supabase лимит 4 письма в час с дефолтного домена. Для прода:

1. Зарегистрируйся на https://resend.com (3000 писем/месяц бесплатно)
2. В Resend → **API Keys** → create key
3. Supabase → **Project Settings → Auth → SMTP Settings** → введи:
   - **Host**: `smtp.resend.com`
   - **Port**: `465`
   - **Username**: `resend`
   - **Password**: твой API key
   - **Sender name**: `Hidden`
   - **Sender email**: `noreply@твой-домен.com` (надо иметь свой домен) или временно `onboarding@resend.dev`
4. Save

---

## Часть 3. Тест

1. Открой `https://hidden.pages.dev`
2. Welcome → **Войти / Создать аккаунт**
3. Зарегистрируйся (email + пароль ≥6 символов)
4. Если Confirm email = OFF → попадёшь в онбординг сразу
5. Если ON → ссылка из письма → онбординг
6. Пройди онбординг → карта
7. Дай разрешение на геолокацию (если не в Москве, увидишь карту Москвы и подпись своего города)
8. Проверь что **Profile → видно твоё имя/email и кнопка «Выйти»**

В Supabase **Authentication → Users** должен появиться твой email.

---

## Часть 4. Обновление сайта

При следующих изменениях `index.html`:

### Вариант A — через дашборд (drag&drop)
1. Cloudflare → твой проект Pages → **Create deployment** (или кнопка наверху)
2. Перетащи папку → Deploy
3. Через 30 сек обновлённая версия доступна по тому же URL

### Вариант B — через Git (для тех, кто использует GitHub)
1. Подключи репозиторий в Cloudflare Pages → **Settings → Builds & deployments**
2. После каждого `git push` Cloudflare автоматически задеплоит новую версию

---

## Часть 5. Свой домен (опционально)

Если купил домен (например, `hidden.run`):

1. Cloudflare Pages → твой проект → **Custom domains → Set up a custom domain**
2. Введи `hidden.run` (или сабдомен `app.hidden.run`)
3. Cloudflare скажет какие DNS-записи добавить в твоего регистратора (или попросит передать DNS-зону Cloudflare)
4. После настройки приложение будет на `https://hidden.run` с автоматическим SSL

После подключения домена:
- В Supabase → URL Configuration → обнови **Site URL** = `https://hidden.run`
- В Redirect URLs → добавь `https://hidden.run/**`

---

## Что в итоге

| Компонент | URL | Стоимость |
|---|---|---|
| Хостинг | https://hidden.pages.dev | бесплатно, без лимитов |
| База данных + Auth | https://cyfpmdelhdlkiqygwrzu.supabase.co | бесплатно (до 50k MAU) |
| Карты | OpenStreetMap через Leaflet | бесплатно |
| Routing маршрутов | GraphHopper API | 500 запросов/день бесплатно |
| Шрифты | Google Fonts (Inter) | бесплатно |
| Аналитика | Supabase events | бесплатно (в рамках БД) |

Никаких подписок и платных сервисов. Можно запускать.

---

## Решение проблем после деплоя

| Симптом | Решение |
|---|---|
| Welcome не открывается | F12 → Console. Скорее всего ошибка в путях `./assets/` — проверь что папка assets залилась в Cloudflare |
| После регистрации не приходит письмо | На free-tier Supabase лимит 4/час. Подожди или настрой свой SMTP. ИЛИ выключи Confirm email на dev. |
| Ссылка из письма ведёт на `localhost:3000` | Site URL в Supabase не обновлён. Поменяй на production-URL. |
| После клика по ссылке из письма — белый экран | Redirect URLs не содержит production-URL с `/**`. Добавь. |
| Карта не появляется | F12 → Console → `Leaflet not loaded` означает что unpkg.com заблокирован. Должен сработать SVG-fallback с картой Москвы. Если и его нет — проблема в JS, пришли ошибку. |

---

## Чек-лист готовности

После всех шагов проверь:

- [ ] `https://hidden.pages.dev` открывается, welcome-экран виден
- [ ] Карта показывается на главной (либо реальные тайлы CartoDB, либо SVG-карта Москвы)
- [ ] Точки маршрутов кликабельны → открывается routeDetail с круговой линией пути
- [ ] Можно зарегистрироваться (email + пароль)
- [ ] После регистрации запускается онбординг (5 вопросов)
- [ ] После онбординга — карта с маршрутами
- [ ] Profile → видно имя/email
- [ ] Logout → возврат на welcome → можно зайти обратно (повторный онбординг НЕ показывается)
- [ ] **Pro paywall**: открывается с большой иконкой зайца и текстом «Стань Pro»
- [ ] **Pre-run ритуал**: 3 шага (настроение → намерение → готов)
- [ ] **Post-run ритуал**: 2 шага (как сейчас → заметка)
- [ ] **Дневник** показывает запись после пробежки
- [ ] **Генерация AI-маршрута**: запрос 3-5 км → маршрут ~4 км (не 13)
