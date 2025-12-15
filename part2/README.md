# Partie 2 : Playbook Ansible pour Automatisation de Création d'Utilisateurs

## 📋 Description

Ce playbook Ansible automatise la création d'utilisateurs sur des serveurs Linux distants avec les mêmes fonctionnalités que le script Bash, plus l'envoi automatique d'emails de bienvenue personnalisés.

## 📦 Fichiers

- **create_users.yml**: Playbook principal
- **inventory.ini**: Fichier d'inventaire Ansible
- **users.csv**: Données des utilisateurs (format CSV avec séparateur `;`)
- **sudoers.j2**: Template pour la configuration sudoers
- **welcome.txt.j2**: Template pour le fichier WELCOME.txt
- **welcome_email.txt.j2**: Template pour les emails de bienvenue
- **README.md**: Cette documentation

## 🚀 Installation et configuration

### 1. Installer Ansible

```bash
# Sur Debian/Ubuntu
sudo apt-get update
sudo apt-get install -y ansible

# Sur macOS (avec Homebrew)
brew install ansible

# Vérifier l'installation
ansible --version
```

### 2. Configurer l'inventaire

Éditez `inventory.ini` pour ajouter vos serveurs:

```ini
[servers]
server1 ansible_host=192.168.1.10 ansible_user=root ansible_ssh_private_key_file=~/.ssh/id_rsa
server2 ansible_host=example.com ansible_user=root
localhost ansible_connection=local

[servers:vars]
ansible_become=true
ansible_become_method=sudo
ansible_ssh_port=22
```

### 3. Préparer les données utilisateurs

Éditez `users.csv` au format:
```
username;password;full_name;phone;email;shell
alice;Password123!;Alice Johnson;+237123456789;alice@example.com;/bin/bash
bob;SecurePass456;Bob Smith;+237123456790;bob@example.com;/bin/zsh
```

## 🎯 Utilisation

### Exécution simple sur tous les serveurs

```bash
ansible-playbook -i inventory.ini create_users.yml
```

### Exécution sur un serveur spécifique

```bash
ansible-playbook -i inventory.ini create_users.yml --limit localhost
ansible-playbook -i inventory.ini create_users.yml --limit server1
```

### Mode test (dry-run)

```bash
ansible-playbook -i inventory.ini create_users.yml --check
```

### Exécution avec plus de verbosité

```bash
ansible-playbook -i inventory.ini create_users.yml -vv
ansible-playbook -i inventory.ini create_users.yml -vvv
```

### Exécution avec variables personnalisées

```bash
ansible-playbook -i inventory.ini create_users.yml \
  -e "ssh_port=2222" \
  -e "disk_quota_gb=20"
```

## 🔧 Variables disponibles

| Variable | Défaut | Description |
|----------|--------|-------------|
| `group_name` | `students-inf-361` | Nom du groupe à créer |
| `ssh_port` | `22` | Port SSH du serveur |
| `disk_quota_gb` | `15` | Quota disque en Go par utilisateur |
| `memory_limit_percent` | `20` | Limite mémoire en % de la RAM |
| `users_file` | `users.csv` | Fichier source des utilisateurs |

## ✨ Fonctionnalités principales

### 1. **Gestion des groupes**
- Création du groupe `students-inf-361`
- Configuration automatique

### 2. **Création d'utilisateurs**
- Lecture automatique du fichier CSV
- Création avec tous les paramètres
- Gestion des commentaires (full_name, phone, email)

### 3. **Authentification SSH**
- Support des clés publiques
- Installation de packages nécessaires
- Configuration de sudoers

### 4. **Gestion des mots de passe**
- Hachage SHA-512 automatique
- Forçage du changement à la première connexion

### 5. **Gestion des shells**
- Vérification de disponibilité
- Installation automatique (zsh, ksh)
- Fallback à bash en cas d'échec

### 6. **Configuration de l'environnement**
- Création de WELCOME.txt personnalisé
- Intégration dans .bashrc
- Chaque utilisateur voit son message à la connexion

### 7. **Limites de ressources**
- Quota disque: 15 GB (configurable)
- Limite mémoire: 20% (configurable)
- Configuration via quotas système

### 8. **Envoi d'emails**
- Email personnalisé pour chaque utilisateur
- Contient toutes les informations de connexion
- Instructions SSH pour tous les OS
- Utilise le serveur mail local

## 📧 Contenu de l'email de bienvenue

L'email envoyé à chaque utilisateur contient:
- Nom d'utilisateur et mot de passe initial
- Adresse IP et port SSH du serveur
- Commande SSH de connexion
- Instructions pour configurer les clés SSH (Linux, Mac, Windows)
- Informations sur les quotas et les limites
- Contacts d'assistance

## 🔐 Sécurité

- ✅ Authentification Ansible sécurisée
- ✅ Mots de passe hachés en SHA-512
- ✅ Gestion des permissions (sudoers validé)
- ✅ Restriction de la commande `su` par groupe
- ✅ Logging automatique de toutes les opérations

## 🛠️ Dépannage

### Erreur: "Unable to connect to server"
```bash
# Vérifier la connectivité
ansible -i inventory.ini servers -m ping

# Vérifier les credentials SSH
ssh -i ~/.ssh/id_rsa root@server_ip
```

### Erreur: "Permissions denied (publickey)"
```bash
# Ajouter la clé SSH à l'agent
ssh-add ~/.ssh/id_rsa

# Ou spécifier dans l'inventaire
ansible_ssh_private_key_file=~/.ssh/id_rsa
```

### Les emails ne s'envoient pas
```bash
# Vérifier que le serveur mail est configuré
sudo systemctl status postfix
# ou
sudo systemctl status sendmail

# Installer si manquant
sudo apt-get install -y mailutils
```

### Erreur: "Module not found"
```bash
# Installer les collections Ansible nécessaires
ansible-galaxy collection install community.general

# Ou via pip
pip3 install ansible-core
```

## 📋 Exemple de sortie complète

```
PLAY [Création automatique d'utilisateurs Linux avec Ansible] *****

TASK [Afficher les informations du serveur] **************************
ok: [localhost] => {
    "msg": "╔════════════════════════════════════════════════════════════╗\n║ Playbook Ansible - Création d'Utilisateurs              ║\n║ Serveur: localhost\n║ Groupe: students-inf-361\n║ Adresse IP: 127.0.0.1\n╚════════════════════════════════════════════════════════════╝\n"
}

TASK [Créer le groupe students-inf-361] ****************************
changed: [localhost]

TASK [Créer l'utilisateur alice] **********************************
changed: [localhost]

TASK [Définir les mots de passe des utilisateurs] ******************
ok: [localhost] (item=alice)

...

PLAY RECAP *************************************************************
localhost : ok=25 changed=12 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0

╔════════════════════════════════════════════════════════════╗
║             Exécution du playbook terminée                ║
║ ✓ Groupe students-inf-361 configuré
║ ✓ Utilisateurs créés: 5
...
```

## 📚 Documentation Ansible

- [Documentation officielle Ansible](https://docs.ansible.com/)
- [Modules utilisateurs](https://docs.ansible.com/ansible/latest/collections/ansible/builtin/user_module.html)
- [Gestion SSH](https://docs.ansible.com/ansible/latest/user_guide/connection_details_and_authentication.html)
- [Templates Jinja2](https://docs.ansible.com/ansible/latest/user_guide/playbooks_templating.html)

