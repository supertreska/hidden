# Настройка Supabase для Hidden

После деплоя приложения нужно настроить Supabase, чтобы заработала регистрация и вход.

В Hidden используется **только email + пароль** (плюс magic link — вход по ссылке на email без пароля). Google OAuth убран, чтобы не платить за публикацию OAuth Consent Screen.

---

## Быстрый чек-лист

- [ ] Применить SQL-схему из `SUPABASE_SCHEMA.sql`
- [ ] Email provider включён (по умолчанию)
- [ ] Confirm email: OFF на dev, ON на проде
- [ ] Site URL — `https://твой-домен.pages.dev` (или localhost для dev)
- [ ] Redirect URLs — список всех доменов с маской `/**`
- [ ] anon/publishable key и URL вписаны в `index.html` (они уже там)

---

## 1. Применить SQL-схему

Создаст таблицы `profiles`, `user_prefs`, `runs`, `saved_routes`, `events` + триггер, который автоматически создаёт профиль при регистрации.

1. https://supabase.com/dashboard/project/cyfpmdelhdlkiqygwrzu
2. Сайдбар → **SQL Editor → New query**
3. Открой `SUPABASE_SCHEMA.sql` (лежит рядом с `index.html`), скопируй всё содержимое
4. Вставь в Editor → нажми **Run** (внизу справа или ⌘+Enter)
5. Ожидаемо: «Success. No rows returned.»

Если ошибка `relation "auth.users" does not exist` — подожди 30 секунд (Supabase ещё инициализирует auth-схему) и попробуй ещё раз.

### Проверь

**Table Editor** → должны быть таблицы:
- `profiles`
- `user_prefs`
- `runs`
- `saved_routes`
- `events`

## 2. Email provider

**Authentication → Providers → Email** — должен быть включён (это дефолт). Проверь что **Enable Email provider** = ON. **Save**.

## 3. Confirm email — главная развилка

**Authentication → Providers → Email → Confirm email**:

| Состояние | Что происходит |
|---|---|
| **OFF** | Пользователь ввёл email + пароль → сразу попал в приложение |
| **ON** (по умолчанию) | Письмо со ссылкой → клик → редирект на Site URL → вход |

### Что выбрать

- **На dev (`http://localhost:8000`)**: выключи **OFF** — не возиться с письмами
- **На проде (когда задеплоил)**: включи **ON** — защита от фейк-регистраций

## 4. Site URL и Redirect URLs

**Authentication → URL Configuration**:

- **Site URL** — основной домен:
  - dev: `http://localhost:8000`
  - prod: `https://твой-проект.pages.dev` (или свой домен)
- **Redirect URLs** — все домены, на которые разрешён редирект. Перечисляешь все нужные:
  ```
  http://localhost:8000/**
  https://твой-проект.pages.dev/**
  ```
  Маска `/**` (две звёздочки) разрешает любые подпути.

**Save changes**.

## 5. Ключи в коде

В `index.html` уже подставлены:

```javascript
const SUPABASE_CONFIG = {
  url:     'https://cyfpmdelhdlkiqygwrzu.supabase.co',
  anonKey: 'sb_publishable_97CaP92QTo5O4y7r94pRtA_YJvBM8uQ',
  ...
};
```

И в `<head>`:
```html
<script type="module">
  import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
  window.supabase = createClient(
    'https://cyfpmdelhdlkiqygwrzu.supabase.co',
    'sb_publishable_97CaP92QTo5O4y7r94pRtA_YJvBM8uQ'
  )
</script>
```

Если меняешь проект Supabase — обнови оба места.

---

## Тест

1. Открой приложение (localhost или production-URL)
2. Welcome → **«Войти / Создать аккаунт»**
3. Таб **«Регистрация»** → email + пароль (≥6 символов) → **«Создать аккаунт»**
4. Если **Confirm email = OFF** → попадаешь в онбординг (5 вопросов) → карта
5. Если **Confirm email = ON** → ждёшь письмо, клик по ссылке → онбординг

Проверка зарегистрированных пользователей: **Authentication → Users**.

---

## Production — что обновить когда задеплоишь

1. **Authentication → URL Configuration**:
   - Site URL: production-URL
   - Redirect URLs: добавь production + оставь localhost
2. **Confirm email**: переключи в **ON**
3. (опционально) **Свой SMTP** для писем — на free-tier Supabase лимит 4 письма в час с дефолтного домена `mail.app.supabase.io`. Для прода настрой свой:
   - **Project Settings → Auth → SMTP Settings**
   - Resend (https://resend.com — 3000 писем/месяц бесплатно)
   - Или Postmark / SendGrid / другой провайдер
4. (опционально) **Email Templates на русский** — **Authentication → Email Templates**. По умолчанию письма на английском.

---

## Решение проблем

| Симптом | Причина | Решение |
|---|---|---|
| Кнопка не реагирует | `window.supabase` не загрузился | F12 → Console, проверь URL и anonKey в коде |
| «User already registered» | Email уже есть | Зайди через **«Войти»**, не **«Регистрация»** |
| «Email not confirmed» | Confirm email = ON, ссылка не нажата | Кликни ссылку из письма ИЛИ выключи Confirm email |
| «Password should be at least 6 characters» | Короткий пароль | Введи длиннее |
| «Invalid login credentials» | Неправильный пароль или email не существует | Проверь, при необходимости — сбрось через DB |
| Письмо приходит, но ссылка ведёт на localhost:3000 | Site URL = дефолтный | В Supabase: Site URL → твой реальный URL |
| Письмо не приходит вообще | Лимит 4/час на дефолтном SMTP | Подожди час ИЛИ настрой свой SMTP |
| Профиль пустой после регистрации | Триггер `handle_new_user` не отработал | Supabase Logs → Postgres Logs, найди ошибку. Возможно SQL-схема не применена. |

---

## Безопасность

- ❌ Никогда не клади **service_role** key в код — только **anon** / **publishable**
- ✅ RLS политики настроены в SQL-схеме — пользователь видит только свои данные
- ✅ Триггер автоматически создаёт профиль при регистрации
- ✅ Пароли хешируются Argon2id — в БД в открытом виде их нет

## Полезные ссылки

- Project Dashboard: https://supabase.com/dashboard/project/cyfpmdelhdlkiqygwrzu
- Auth Users: https://supabase.com/dashboard/project/cyfpmdelhdlkiqygwrzu/auth/users
- SQL Editor: https://supabase.com/dashboard/project/cyfpmdelhdlkiqygwrzu/sql
- Settings → API: https://supabase.com/dashboard/project/cyfpmdelhdlkiqygwrzu/settings/api
- Supabase Auth docs: https://supabase.com/docs/guides/auth
