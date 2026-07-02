# Развёртывание portfolio-site на VPS

> Инструкция для ручного деплоя. Не затрагивает существующие проекты на сервере.

## Предварительные требования

- Docker Engine ≥ 24
- Docker Compose v2 (`docker compose`)
- Свободный TCP-порт на хосте (рекомендуется **8081**)

## 1. Подготовка каталога на VPS

```bash
sudo mkdir -p /opt/portfolio-site
sudo chown "$USER:$USER" /opt/portfolio-site
cd /opt/portfolio-site
```

## 2. Копирование проекта

С локальной машины (пример через `scp`):

```bash
scp -r \
  index.html about.html portfolio.html avatar.png favicon.svg robots.txt sitemap.xml \
  Dockerfile docker-compose.yml .dockerignore .env.example \
  nginx/ \
  user@YOUR_VPS_IP:/opt/portfolio-site/
```

Или через `git clone` (рекомендуется):

```bash
git clone https://github.com/zuzinamd-creator/portfolio.git /opt/portfolio-site
cd /opt/portfolio-site
```

## 3. Настройка окружения

```bash
cd /opt/portfolio-site
cp .env.example .env   # обязательный шаг перед docker compose up
```

Проверьте свободный порт:

```bash
ss -tlnp | grep -E ':808[0-9]|:908[0-9]'
```

При необходимости измените `HOST_PORT` в `.env`.

## 4. Сборка и запуск

```bash
cd /opt/portfolio-site
docker compose build --no-cache
docker compose up -d
```

Проверка статуса:

```bash
docker compose ps
docker compose logs -f web
curl -s http://127.0.0.1:${HOST_PORT:-8081}/health
```

## 5. Проверка доступности

Откройте в браузере:

- `http://YOUR_VPS_IP:8081/` — главная (`index.html`)
- `http://YOUR_VPS_IP:8081/about.html` — страница «Обо мне»
- `http://YOUR_VPS_IP:8081/health` — healthcheck

## 6. Обновление версии

```bash
cd /opt/portfolio-site
# обновить файлы (git pull / scp)
docker compose build
docker compose up -d
```

## 7. Остановка (только этого проекта)

```bash
cd /opt/portfolio-site
docker compose down
```

## Подключение reverse proxy (будущий этап)

Контейнер слушает **8080** внутри изолированной сети `portfolio-site-network`.
Внешний Nginx/Traefik на хосте может проксировать домен на `127.0.0.1:8081`
без изменений внутри контейнера.

Пример upstream для хостового Nginx:

```nginx
upstream portfolio_site {
    server 127.0.0.1:8081;
}
```
