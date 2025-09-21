#!/usr/bin/env bash

set -e  # Arrête le script en cas d'erreur

echo "🔄 [1] Update package..."
sudo apt update -y

echo "📦 [2] Install dependencies..."
sudo apt install -y ca-certificates curl gnupg lsb-release

echo "🔑 [3] Install GPG Docker key..."
sudo install -m 0755 -d /etc/apt/keyrings
if [ ! -f /etc/apt/keyrings/docker.asc ]; then
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
else
  echo "✅ Key already set. Skip this step..."
fi

echo "📋 [4] Add Docker repository to APT source..."
if [ ! -f /etc/apt/sources.list.d/docker.list ]; then
  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
else
  echo "✅ Repository already set. Skip this step..."
fi
sudo apt update -y

echo "🐳 [5] Install Docker and Docker Compose..."
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "⚙️ [6] Configure Docker..."

# Check if group exists
if getent group docker > /dev/null 2>&1; then
  echo "✅ 'docker' already exists."
else
  echo "➕ Create 'docker' group."
  sudo groupadd docker
fi

# add current user to docker group
if id -nG "$USER" | grep -qw docker; then
  echo "✅ User '$USER' is already in docker group."
else
  echo "👤 Add user '$USER' to Docker group."
  sudo usermod -aG docker $USER
  echo "⚠️ Please, logout and login back to refresh system, then rerun this command."
fi

# Configure le dossier .docker seulement si présent
if [ -d "$HOME/.docker" ]; then
  sudo chown "$USER":"$USER" "$HOME/.docker" -R
  sudo chmod g+rwx "$HOME/.docker" -R
fi

# Active les services (ignore si déjà activés)
sudo systemctl enable docker.service || echo "ℹ️ docker.service already enabled."
sudo systemctl enable containerd.service || echo "ℹ️ containerd.service already enabled."

echo "✅ Installation and configuration done."
echo "ℹ️ If it's the first time, please logout and login back to finish Docker configuration."