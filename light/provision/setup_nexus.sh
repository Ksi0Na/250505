#!/usr/bin/env bash
set -eux

# 1. Удаляем старый контейнер, если есть
docker rm -f nexus || true

# 2. Очищаем всё: остановленные контейнеры, неиспользуемые образы, тома и билд-кеш
docker system prune -af --volumes
docker builder prune -af

# 3. Создаём volume заново
docker volume create nexus-data

# 4. Запускаем Nexus, всегда подтягивая актуальный образ (--pull=always)
docker run -d \
  --name nexus \
  --restart=always \
  --pull=always \
  -p 8081:8081 \
  -v nexus-data:/nexus-data \
  sonatype/nexus3:latest
