#!/bin/bash

# Script d'installation de Docker et Docker Compose pour Debian
# TP SISR - BTS SIO

echo "=== Installation de Docker sur Debian ==="

# Vérifier que le script est lancé avec sudo
if [ "$EUID" -ne 0 ]; then
  echo "ERREUR: Il faut lancer le script avec sudo"
  echo "Exemple: sudo ./installer_docker.sh"
  exit 1
fi

# Détection de la version Debian
DEBIAN_VERSION=$(lsb_release -cs)
echo "Version Debian détectée: $DEBIAN_VERSION"

# Mettre à jour le système
echo "1. Mise à jour du système..."
apt update
apt upgrade -y

# Installer les outils nécessaires
echo "2. Installation des outils..."
apt install -y curl wget gnupg

# Ajouter le dépôt Docker pour Debian
echo "3. Configuration du dépôt Docker..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $DEBIAN_VERSION stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

# Mettre à jour avec le nouveau dépôt
apt update

# Installer Docker
echo "4. Installation de Docker..."
apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Ajouter l'utilisateur au groupe docker
echo "5. Configuration des permissions..."
usermod -aG docker $SUDO_USER

# Installer Docker Compose (version standalone)
echo "6. Installation de Docker Compose..."
curl -L "https://github.com/docker/compose/releases/download/v2.24.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Créer un lien symbolique
ln -sf /usr/local/bin/docker-compose /usr/bin/docker-compose

# Démarrer Docker
echo "7. Démarrage de Docker..."
systemctl start docker
systemctl enable docker

# Afficher les versions installées
echo ""
echo "=== Installation terminée ==="
echo "Docker version:"
docker --version
echo ""
echo "Docker Compose version:"
docker-compose --version
echo ""
echo "Installation réussie sur Debian !"
echo ""
echo "Instructions importantes:"
echo "1. Déconnectez-vous et reconnectez-vous de la VM"
echo "2. Ou exécutez cette commande: newgrp docker"
echo "3. Testez avec: docker run hello-world"
