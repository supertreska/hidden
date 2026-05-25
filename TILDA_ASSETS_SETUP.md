# Подключение брендовых ассетов с Тильды

## 1. Загрузить файлы на Тильду

В админке Тильды → Настройки сайта → Файлы. Загрузи:

**Шрифты** (минимум 3 веса в .woff2):
- `FormaDJRDisplay-Regular.woff2` (вес 400)
- `FormaDJRDisplay-Medium.woff2` (вес 500)
- `FormaDJRDisplay-Bold.woff2` (вес 700)

**Логотипы** (SVG, желательно с уже встроенным цветом или белый на прозрачном):
- `hidden-bird.svg` — только иконка зайца
- `hidden-wordmark.svg` — только текст «HIDDEN»
- `hidden-full.svg` — заяц + текст

Скопируй прямые ссылки на каждый файл (правый клик → «Скопировать URL»). Они выглядят как `https://static.tildacdn.com/tild1234-5678-.../FormaDJRDisplay-Regular.woff2`.

## 2. Подставить ссылки в index.html

### Шрифты

Открой `index.html`, найди блок `@font-face` в `<style>` (он в начале файла) и замени все `REPLACE_PATH` на твои URL:

```css
@font-face {
  font-family: 'Forma DJR';
  src: url('https://static.tildacdn.com/ТВОЙ_PATH/FormaDJRDisplay-Regular.woff2') format('woff2');
  font-weight: 400;
  font-display: swap;
}
/* ... аналогично для Medium (500) и Bold (700) */
```

### TILDA_ASSETS

В JS найди константу `TILDA_ASSETS` и подставь те же URL в `fonts` и URL логотипов в `logo`:

```javascript
const TILDA_ASSETS = {
  fonts: {
    formaDjrRegular: 'https://static.tildacdn.com/ТВОЙ_PATH/FormaDJRDisplay-Regular.woff2',
    formaDjrMedium:  'https://static.tildacdn.com/ТВОЙ_PATH/FormaDJRDisplay-Medium.woff2',
    formaDjrBold:    'https://static.tildacdn.com/ТВОЙ_PATH/FormaDJRDisplay-Bold.woff2',
  },
  logo: {
    bird: 'https://static.tildacdn.com/ТВОЙ_PATH/hidden-bird.svg',
    text: 'https://static.tildacdn.com/ТВОЙ_PATH/hidden-wordmark.svg',
    full: 'https://static.tildacdn.com/ТВОЙ_PATH/hidden-full.svg'
  }
};
```

## 3. Проверить CORS

Если шрифты не загружаются, F12 → Console → ищи ошибки вида `Access to font ... has been blocked by CORS policy`.

Решения:
- **Hosting на Тильде:** обычно работает «из коробки», CORS уже настроен
- **Hosting на стороннем домене:** убедись, что в HTTP-заголовках ответа есть `Access-Control-Allow-Origin: *` или твой домен
- **Совсем нет CORS:** можно встроить шрифты в base64 прямо в CSS (тяжелее, но без сетевых ограничений)

## 4. Проверить рендеринг

Открой `index.html` в браузере. Шрифт должен смениться на Forma DJR.

**Как проверить, что Forma DJR подхватился, а не fallback system-ui:**
1. F12 → выбери любой текст → Computed → Font-family
2. Должно быть `Forma DJR`, а не `system-ui` / `-apple-system`
3. На больших заголовках буквы `a`, `g`, `R` визуально отличаются от стандартных системных шрифтов — Forma имеет узнаваемые скруглённые формы и сжатые пропорции

Если буквы выглядят как стандартный sans-serif — значит, шрифт не загружается. Проверь:
- URL в `@font-face` корректный (открой URL напрямую — должен скачаться файл .woff2)
- Network tab в DevTools показывает 200 OK для .woff2 файлов
- Кодировка `format('woff2')` правильная

## 5. Что если логотипа ещё нет

Пока ассетов нет — приложение использует SVG-fallback. Можно временно оставить `TILDA_ASSETS.logo.bird = ''`. Функция `logoBird()` отрисует пустой `<img onerror>`, который не сломает вёрстку. Но место под лого будет пустым.

Лучше всего нарисовать минимальные SVG прямо сейчас и заменить позже.

## 6. Лицензия Forma DJR

Forma DJR — коммерческий шрифт от David Jonathan Ross (https://djr.com/forma-djr). Убедись, что у тебя есть лицензия на использование (это платный шрифт). Для проекта в проде нужен «Web font license».

Альтернатива на стадии MVP: использовать бесплатный близкий по духу `Inter` или `DM Sans` (как сейчас), пока лицензия не куплена.
