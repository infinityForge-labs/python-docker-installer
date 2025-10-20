#!/bin/bash

# Check if script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (use sudo)"
  exit
fi

echo "Updating package list..."
apt update -y

echo "Installing prerequisites..."
apt install -y curl gnupg lsb-release software-properties-common

# ------------------------
# Install Python 3
# ------------------------
echo "Installing Python 3 and pip..."
apt install -y python3 python3-pip python3-venv

echo "Python version:"
python3 --version
echo "pip version:"
pip3 --version

# ------------------------
# Install Docker
# ------------------------
echo "Setting up Docker repository..."
curl -fsSL https://download.docker.com/linux/$(. /etc/os-release; echo "$ID")/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/$(. /etc/os-release; echo "$ID") \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

echo "Updating package list..."
apt update -y

echo "Installing Docker..."
apt install -y docker-ce docker-ce-cli containerd.io

echo "Adding current user to docker group..."
usermod -aG docker $SUDO_USER

echo "Enabling and starting Docker..."
systemctl enable docker
systemctl start docker

echo "Docker version:"
docker --version

echo "Installation completed! Please log out and log in again to apply Docker group permissions."
