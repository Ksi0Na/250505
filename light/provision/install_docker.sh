#!/usr/bin/env bash
set -euxo pipefail

export DEBIAN_FRONTEND=noninteractive

# 1. Устанавливаем утилиты для добавления репозиториев
apt-get update
apt-get install -y \
  apt-transport-https \
  ca-certificates \
  curl \
  gnupg \
  lsb-release \
  software-properties-common

# 2. Добавляем GPG‑ключ Docker
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# 3. Подключаем официальный репозиторий Docker для Ubuntu Jammy
echo \
  "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
   https://download.docker.com/linux/ubuntu \
   $(lsb_release -cs) stable" \
  > /etc/apt/sources.list.d/docker.list

# 4. Обновляем список пакетов и устанавливаем Docker CE + Compose плагин
apt-get update
apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-compose-plugin \
  curl \
  jq \
  git

# 5. Даем vagrant‑юзеру право запускать docker без sudo
usermod -aG docker vagrant

# (Опционально) заводим /opt/bin для пользовательских скриптов и добавляем в PATH
mkdir -p /opt/bin
echo 'export PATH=/opt/bin:$PATH' > /etc/profile.d/opt-bin.sh
