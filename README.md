# AI Solutions — Portfolio

Профессиональный сайт-портфолио AI Solutions Architect: статический веб-сайт с кейсами, описанием подхода и контактами. Готов к production-развёртыванию через Docker.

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

---

## Key Features

- Production-ready Docker deployment
- Secure non-root Nginx container
- Reverse proxy ready
- SEO optimized (Open Graph, Twitter Cards, robots.txt, sitemap.xml)
- Docker healthcheck endpoint
- Gzip compression
- Security headers
- Responsive design
- Static architecture (no backend required)
- Easy VPS deployment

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
├── README.md               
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

## Контакты

- **GitHub:** [zuzinamd-creator](https://github.com/zuzinamd-creator)
- **Telegram:** [@Margo_AI_Engineer](https://t.me/Margo_AI_Engineer)
