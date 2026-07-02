# AI Solutions — Portfolio

Профессиональный сайт-портфолио AI Solutions Architect: статический веб-сайт с кейсами, описанием подхода и контактами. Готов к production-развёртыванию через Docker.

**Репозиторий:** [github.com/zuzinamd-creator/portfolio](https://github.com/zuzinamd-creator/portfolio)

---

## Назначение проекта

Сайт представляет экспертизу в области внедрения AI-систем для бизнеса.

**Для кого предназначен:**

- потенциальные клиенты и партнёры;
- рекрутеры и hiring-менеджеры;
- коллеги в индустрии AI/автоматизации.

**Какие задачи решает:**

- демонстрирует компетенции и реализованные кейсы;
- объясняет подход к внедрению AI с фокусом на бизнес-результат;
- предоставляет каналы для связи (Telegram, Email, GitHub);
- служит витриной для привлечения проектов и сотрудничества.

---

## Используемые технологии

| Категория | Технологии |
|-----------|------------|
| Frontend | HTML5, CSS3, Vanilla JavaScript |
| Шрифты | Google Fonts (Inter, Space Grotesk) — асинхронная загрузка |
| Контейнеризация | Docker, Docker Compose |
| Веб-сервер | Nginx (`nginxinc/nginx-unprivileged`) |
| SEO | Open Graph, Twitter Cards, `robots.txt`, `sitemap.xml` |
| Инфраструктура | Multi-project VPS, reverse-proxy ready |

Сборщик (webpack, Vite и т.п.) **не используется** — проект разворачивается как готовые статические файлы.

---

## Структура проекта

```text
portfolio/
├── index.html              # Главная страница
├── about.html              # Страница «Обо мне»
├── portfolio.html          # Редирект на / (обратная совместимость)
├── avatar.png              # Фото на странице «Обо мне»
├── favicon.svg             # Иконка сайта
├── robots.txt              # Правила для поисковых роботов
├── sitemap.xml             # Карта сайта (шаблон с YOUR_DOMAIN)
├── Dockerfile              # Production-образ Nginx
├── docker-compose.yml      # Оркестрация контейнера
├── .dockerignore           # Исключения из Docker build context
├── .env.example            # Шаблон переменных окружения
├── .gitignore              # Исключения для Git
├── DEPLOY.md               # Подробная инструкция деплоя на VPS
├── README.md               # Этот файл
└── nginx/
    └── default.conf        # Конфигурация Nginx (gzip, headers, /health)
```

| Файл | Назначение |
|------|------------|
| `index.html` | Лендинг с кейсами, экспертизой и контактами |
| `about.html` | Биография, образование, технологический стек |
| `portfolio.html` | HTTP-редирект на главную (`noindex`) |
| `nginx/default.conf` | Раздача статики, сжатие, security headers, healthcheck |
| `docker-compose.yml` | Изолированный стек с собственной сетью и портом |
| `.env.example` | Настройка порта и имени проекта без секретов |

---

## Локальный запуск

### Требования

- Любой современный браузер
- Python 3 **или** Node.js (для локального HTTP-сервера)

### Вариант 1: Python

```bash
cd portfolio
python -m http.server 8080
```

Откройте в браузере: [http://localhost:8080](http://localhost:8080)

### Вариант 2: Node.js (npx)

```bash
cd portfolio
npx serve -l 8080
```

### Проверка страниц

| URL | Страница |
|-----|----------|
| `http://localhost:8080/` | Главная |
| `http://localhost:8080/about.html` | Обо мне |
| `http://localhost:8080/health` | Healthcheck (только в Docker/Nginx) |

> При локальном запуске через `python -m http.server` endpoint `/health` недоступен — это нормально. Healthcheck работает только в Docker-контейнере с Nginx.

---

## Запуск через Docker

### Требования

- Docker Engine ≥ 24
- Docker Compose v2

### Быстрый старт

```bash
# 1. Клонировать репозиторий
git clone https://github.com/zuzinamd-creator/portfolio.git
cd portfolio

# 2. Создать файл окружения (обязательно перед запуском)
cp .env.example .env

# 3. Собрать и запустить
docker compose build
docker compose up -d

# 4. Проверить статус
docker compose ps
curl http://127.0.0.1:8081/health
```

Сайт доступен по адресу: **http://localhost:8081**

### Управление

```bash
# Логи
docker compose logs -f web

# Остановка
docker compose down

# Пересборка после изменений
docker compose build && docker compose up -d
```

### Устранение неполадок

| Симптом | Решение |
|---------|---------|
| `env file .env not found` | Выполните `cp .env.example .env` |
| `Bind for 0.0.0.0:8081 failed` | Порт занят — измените `HOST_PORT` в `.env` |
| В логах: `read-only file system?` | Информационное сообщение entrypoint Nginx при `read_only: true`; на работу не влияет |

---

## Production-развертывание

Проект предназначен для размещения на VPS в изолированном Docker-стеке рядом с другими проектами.

**Краткий процесс:**

1. Клонировать репозиторий на сервер в отдельный каталог (например, `/opt/portfolio-site`).
2. Создать `.env` из `.env.example`, выбрать свободный порт.
3. Выполнить `docker compose build && docker compose up -d`.
4. Проверить доступность по `http://SERVER_IP:PORT`.

Подробная пошаговая инструкция — в [DEPLOY.md](DEPLOY.md).

Контейнер готов к подключению внешнего reverse proxy (Nginx / Traefik) без изменений внутри образа.

---

## Переменные окружения

Файл `.env` **не включён в репозиторий**. Используйте `.env.example` как шаблон:

```bash
cp .env.example .env
```

| Переменная | По умолчанию | Описание |
|------------|--------------|----------|
| `COMPOSE_PROJECT_NAME` | `portfolio-site` | Имя проекта Docker Compose (изоляция от других стеков) |
| `HOST_PORT` | `8081` | Порт на хосте, пробрасываемый в контейнер (`8080`) |
| `IMAGE_TAG` | `latest` | Тег Docker-образа для версионирования |

Секреты (API keys, пароли) **не требуются** — сайт полностью статический.

---

## Архитектура проекта

```text
Browser → VPS :HOST_PORT → Docker (portfolio-site-web) → Nginx :8080 → Static files
```

### Почему Docker

- **Изоляция** — проект не конфликтует с другими контейнерами на VPS.
- **Воспроизводимость** — одинаковое окружение локально и на сервере.
- **Простота обновления** — `git pull` + `docker compose up -d`.

### Почему Nginx

- Production-ready раздача статики с корректными MIME-типами.
- Gzip-сжатие (~200 KB HTML сжимается в 5–6 раз).
- Security headers (X-Frame-Options, X-Content-Type-Options и др.).
- Healthcheck endpoint `/health` для мониторинга.
- Non-root образ (`nginxinc/nginx-unprivileged`) — принцип наименьших привилегий.

### Готовность к reverse proxy

- Контейнер слушает `127.0.0.1:HOST_PORT` на хосте.
- Внутри контейнера — порт `8080`, без привязки к домену.
- Относительные URL в HTML — нет hardcoded production-домена.
- Шаблоны `YOUR_DOMAIN` в SEO-метаданных заменяются при подключении DNS.

---

## Roadmap

- [ ] Подключение собственного домена
- [ ] HTTPS через reverse proxy (Let's Encrypt)
- [ ] Замена `YOUR_DOMAIN` в canonical, OG и sitemap
- [ ] Локальное хранение шрифтов (self-host Google Fonts)
- [ ] Оптимизация `avatar.png` (WebP, ~100 KB)
- [ ] Минификация inline CSS/JS
- [ ] CI/CD (GitHub Actions: lint, build, push image)
- [ ] Автоматический деплой на VPS
- [ ] Аналитика (Plausible / Umami / GA4)
- [ ] LICENSE (MIT — см. рекомендацию ниже)

---

## Лицензия

Файл `LICENSE` в репозитории **отсутствует**.

**Рекомендация: [MIT License](https://opensource.org/license/mit)**

| Критерий | Почему MIT |
|----------|------------|
| Тип проекта | Портфолио / витрина, не коммерческий SaaS |
| Цель публикации | Демонстрация навыков, открытый исходный код |
| Простота | Короткий текст, понятный юридически |
| Совместимость | Стандарт для open-source, не ограничивает использование кода |

Если планируется запрет на коммерческое использование дизайна — рассмотрите **CC BY-NC-SA 4.0** (только для контента, не для кода).

Для добавления лицензии создайте файл `LICENSE` вручную через [choosealicense.com](https://choosealicense.com/).

---

## Контакты

- **GitHub:** [zuzinamd-creator](https://github.com/zuzinamd-creator)
- **Telegram:** [@Margo_AI_Engineer](https://t.me/Margo_AI_Engineer)
