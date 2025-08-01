# Уровень Light

---

Задание выполнялось в локальной среде на виртуальных машинах, развернутых на Virtualbox через Vagrant.

| OC/ПО      | Версия           |
|:-----------|:-----------------|
| Система    | Win 10 Home 22H2 |
| Virtualbox | 7.1.8            |
| Vagrant    | 2.4.5            |

 Данные для входа:

 | Пользователь | vagrant  |
 |:-------------|:---------|
 | Пароль       | vagrant  |

## Описание

Создается 3 машины (см. [Vagrantfile](Vagrantfile)), 
на каждую устанавливается [docker и утилиты](provision/install_docker.sh).
На nexus01 запускается [Sonatype Nexus](provision/setup_nexus.sh).

Остальное делалось руками через `vagrant ssh <имя_машины>`.

## Sonatype Nexus
| Логин   | Пароль          |
|:--------|:----------------|
| admin   | ZyU-kW7-eth-J7L |
| deusops | Rnu-CmX-mkD-dWW |

![img.png](pictures/img.png)

## Docker-compose.yml, поднимающий Nexus
 ```
 version: '3.8'

services:
  postgres:
    image: postgres:13
    environment:
      POSTGRES_USER: nexus
      POSTGRES_PASSWORD: nexus123
      POSTGRES_DB: nexusdb
    volumes:
      - pg-data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD", "pg_isready", "-U", "nexus"]
      interval: 15s
      retries: 5

  nexus:
    image: sonatype/nexus3:latest
    depends_on:
      postgres:
        condition: service_healthy
    ports:
      - "8081:8081"   # UI
      - "5000:5000"   # hosted
      - "5001:5001"   # proxy
      - "5002:5002"   # group
    environment:
      DB_VENDOR: postgres
      DB_ADDR: postgres
      DB_PORT: 5432
      DB_USER: nexus
      DB_PASSWORD: nexus123
      DB_DATABASE: nexusdb
    volumes:
      - nexus-data:/nexus-data
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8081/"]
      interval: 15s
      retries: 5

volumes:
  pg-data:
  nexus-data:
    external: true
 ```

## app01. Dockerfile для приложения
```
FROM python:3.9-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --upgrade pip \
 && pip install -r requirements.txt

COPY . .

RUN chmod +x init.sh

EXPOSE 8000

ENTRYPOINT ["./init.sh"]
CMD ["python3", "manage.py", "runserver", "0.0.0.0:8000"]
```

## Примечания
Изменен init.sh
```
#!/usr/bin/env sh
set -e

# Переменные для супер-юзера
user=admin
email=admin@example.com
password=pass

# 1. Убедиться, что есть папка и файл базы
mkdir -p db
touch db/db.sqlite3
chmod 666 db/db.sqlite3

# 2. Прогоняем миграции
python3 manage.py migrate --noinput

# 3. Создаём супер-пользователя, если его ещё нет
python3 manage.py shell <<EOF
from django.contrib.auth.models import User
if not User.objects.filter(username="${user}").exists():
    User.objects.create_superuser("${user}", "${email}", "${password}")
EOF

# 4. Запускаем основную команду (из Dockerfile CMD)
exec "$@"
```

Создан /etc/docker/daemon.json с привилегиями root
```
{
  "insecure-registries": [
    "192.168.56.10:5000"
  ]
}
```
