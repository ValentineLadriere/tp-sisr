**Script bash installation docker et docker compose**

![alt text](<Capture du 2025-11-26 09-02-56.png>) ![alt text][def]



WORDPRESS: http://192.168.20.35:8080

ZABBIX: http://192.168.20.35:8081


[def]: <Capture du 2025-11-26 09-03-23.png>

    **Le script install_docker.sh a été développé pour :**

Vérifier les privilèges administrateur.

Mettre à jour les paquets système.

Ajouter le dépôt officiel Docker.

Installer Docker Engine et Docker Compose (standalone).

Configurer les permissions utilisateur.

Tester l’installation avec docker --version et docker-compose --version.

Déploiement des services avec Docker Compose



    **Le fichier docker-compose.yml définit deux stacks :**

**Stack WordPress :**

MySQL 8.0 + WordPress

Port 8080 exposé

Variables d’environnement pour la base de données

Volumes persistants pour les données

**Stack Zabbix :**

MySQL 8.0 + Zabbix Server + Zabbix Web (Nginx)

Port 8081 exposé

Liaison entre les conteneurs via depends_on

**


    **Script : install_docker.sh**
*

    Vérification des privilèges root
![alt text](<Capture du 2025-12-03 08-38-52-1.png>)

$EUID : Variable système contenant l'ID de l'utilisateur effectif

-ne 0 : "Not Equal to 0" - vérifie si l'utilisateur n'est pas root

exit 1 : Termine le script avec un code d'erreur (1 = échec)

    Détection de la version Debian

![alt text](<Capture du 2025-12-03 08-39-48-1.png>)

lsb_release -cs :

lsb_release : Affiche les informations LSB (Linux Standard Base)

-cs : Options combinées -c (codename) et -s (short format)

Exemple : Retourne "bookworm" pour Debian 12

$(...) : Capture la sortie de la commande dans la variable

    Mise à jour du système

![alt text](<Capture du 2025-12-03 08-41-45-1.png>)

apt update : Met à jour la liste des paquets disponibles

apt upgrade -y :

upgrade : Met à jour les paquets installés

-y : Répond automatiquement "yes" aux prompts

    Installation des outils nécessaires

![alt text](<Capture du 2025-12-03 08-42-30-1.png>)

curl : Client HTTP pour télécharger des fichiers

wget : Alternative à curl pour téléchargements

gnupg : Implémentation GNU de PGP pour gérer les clés de sécurité

    Configuration du dépôt Docker

![alt text](<Capture du 2025-12-03 08-43-06-1.png>)

install : Crée des fichiers/dossiers avec permissions

-m 0755 : Permissions (rwxr-xr-x)

-d : Crée un répertoire

![alt text](<Capture du 2025-12-03 08-43-52-1.png>)
 
curl -fsSL :

-f : Fail silently (pas d'output en cas d'erreur)

-s : Silent mode

-S : Show errors même en silent mode

-L : Follow redirects

gpg --dearmor : Convertit la clé ASCII-armored en format binaire

-o : Spécifie le fichier de sortie

![alt text](<Capture du 2025-12-03 08-44-41-1.png>)

chmod a+r : Donne les permissions de lecture à "all" (tous les utilisateurs)

![alt text](<Capture du 2025-12-03 08-45-16-1.png>)

dpkg --print-architecture : Affiche l'architecture système (ex: amd64, arm64)

signed-by : Spécifie la clé GPG pour vérifier les paquets

tee : Écrit à la fois dans un fichier et affiche dans stdout

 /dev/null : Redirige la sortie vers le néant (pas d'affichage)

    Installation de Docker

![alt text](<Capture du 2025-12-03 08-45-16-1-1.png>)

docker-ce : Docker Community Edition

docker-ce-cli : Command Line Interface

containerd.io : Runtime de conteneurs

docker-buildx-plugin : Extension pour multi-architecture builds

docker-compose-plugin : Plugin Docker Compose intégré

    Ajout de l'utilisateur au groupe docker

![alt text](<Capture du 2025-12-03 08-46-33-1.png>)

usermod : Modifie un utilisateur existant

-aG : "Append to Group" - ajoute aux groupes existants sans retirer les autres

$SUDO_USER : Variable contenant le nom de l'utilisateur qui a lancé sudo

    Installation de Docker Compose standalone

 ![alt text](<Capture du 2025-12-03 08-47-18-1.png>)

-L : Follow redirects (GitHub utilise des redirects)

$(uname -s) : Nom du système d'exploitation (Linux, Darwin)

$(uname -m) : Architecture machine (x86_64, aarch64)

-o : Output file

![alt text](<Capture du 2025-12-03 08-47-54-1.png>)

chmod +x : Rend le fichier exécutable

![alt text](<Capture du 2025-12-03 08-48-20-1.png>)

ln -sf : Crée un lien symbolique forcé (overwrite si existe)

Permet d'utiliser docker-compose depuis n'importe où

    Gstion des services système

![alt text](<Capture du 2025-12-03 08-48-58-1.png>)

systemctl start : Démarre le service immédiatement

systemctl enable : Active le démarrage automatique au boot


**

    **Fichier : docker-compose.yml**

*

    Structure de base

version: '3' : Version du format docker-compose (compatible avec les fonctionnalités utilisées)

    Déclaration des services
**Service WordPress Database**

![alt text](<Capture du 2025-12-03 08-51-05-1.png>)

image: mysql:8.0 : Utilise l'image MySQL version 8.0 de Docker Hub

container_name : Nom personnalisé du conteneur (facilite les références)

restart: always : Redémarre automatiquement si le conteneur s'arrête

![alt text](<Capture du 2025-12-03 08-51-46-1.png>)

environment : Variables d'environnement passées au conteneur

Variables spécifiques à l'image MySQL pour la configuration initiale

![alt text](<Capture du 2025-12-03 08-52-16-1.png>)

volumes : Montage de volumes pour la persistance

wp_db_data:/var/lib/mysql : Montage d'un volume nommé au chemin de données MySQL

**Service WordPress**

![alt text](<Capture du 2025-12-03 08-53-23-1.png>)

ports : Mappage des ports

"8080:80" : Port 8080 de l'hôte → Port 80 du conteneur

![alt text](<Capture du 2025-12-03 08-53-55-1.png>)

Variables spécifiques WordPress pour se connecter à la base de données

WORDPRESS_DB_HOST: wordpress-db : Utilise le nom du service comme hostname (résolution DNS interne Docker)

![alt text](<Capture du 2025-12-03 08-54-27-1.png>)

depends_on : Dépendances entre services

Assure que wordpress-db est démarré avant wordpress

**Service Zabbix Server**

![alt text](<Capture du 2025-12-03 08-54-55-1.png>)

image: zabbix/zabbix-server-mysql:latest : Image officielle Zabbix avec support MySQL

DB_SERVER_HOST: zabbix-db : Variable attendue par Zabbix pour localiser la base

**Service Zabbix Web**

![alt text](<Capture du 2025-12-03 08-55-50-1.png>)

ZBX_SERVER_HOST: zabbix-server : Spécifie à Zabbix Web où trouver le serveur Zabbix

**Déclaration des volumes**

![alt text](<Capture du 2025-12-03 08-56-20-1.png>)

Définit les volumes nommés utilisés dans les services

Créés automatiquement par Docker si n'existent pas

Permettent la persistance des données entre redémarrages

    Commandes Docker utiles

    Lancement des services
    docker-compose up -d
        up : Crée et démarre tous les services

        -d : "Detached mode" - exécute en arrière-plan
    
    Arrêt des services
    docker-compose down
        down : Arrête et supprime les conteneurs, réseaux, mais conserve les volumes
     
    Vérification des conteneurs
    docker ps
        ps : Liste les conteneurs en cours d'exécution

        Ajouter -a pour voir tous les conteneurs (même arrêtés)
    
    Consultation des logs
    docker-compose logs -f wordpress
        logs : Affiche les logs d'un service

        -f : "Follow" - affiche les logs en temps réel


