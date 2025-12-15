# Partie 1 : Script Bash pour Automatisation de Création d'Utilisateurs

## 📋 Description

Ce script Bash automatise la création d'utilisateurs Linux en masse à partir d'un fichier source (`users.txt`). Il gère tous les aspects de la création et de la configuration, y compris:
- Création de groupe
- Création d'utilisateurs avec shells personnalisés
- Configuration SSH et sudo
- Gestion des ressources (quota disque, limite mémoire)
- Messages de bienvenue personnalisés
- Logging complet de toutes les opérations

## 📦 Fichiers

- **create_users.sh**: Script principal d'automatisation
- **users.txt**: Fichier source contenant les données utilisateurs
- **README.md**: Cette documentation

## 📄 Format du fichier users.txt

```
username;password;full_name;phone;email;preferred_shell
```

### Exemple:
```
alice;Password123!;Alice Johnson;+237123456789;alice@example.com;/bin/bash
bob;SecurePass456;Bob Smith;+237123456790;bob@example.com;/bin/zsh
charlie;MyPassword789;Charlie Brown;+237123456791;charlie@example.com;/bin/bash
```

## 🚀 Utilisation

### Prérequis:
- Accès root ou sudo
- Fichier `users.txt` dans le même répertoire que le script
- Permissions d'exécution sur le script

### Exécution:

**Avec le groupe par défaut (students-inf-361):**
```bash
sudo ./create_users.sh
```

**Avec un groupe personnalisé:**
```bash
sudo ./create_users.sh mon-groupe-personnalise
```

## ✨ Fonctionnalités principales

### 1. **Création de groupe**
- Crée automatiquement le groupe `students-inf-361`
- Peut être personnalisé via paramètre

### 2. **Création d'utilisateurs**
- Crée chaque utilisateur avec ses propriétés:
  - Nom d'utilisateur
  - Nom complet, téléphone et email (stockés dans les commentaires)
  - Shell préféré
  - Répertoire personnel

### 3. **Configuration SSH & Shell**
- Vérification de la disponibilité du shell
- Installation automatique si manquant (/bin/zsh, /bin/ksh, /bin/tcsh)
- Réattribution à /bin/bash en cas d'échec d'installation

### 4. **Gestion des mots de passe**
- Hachage SHA-512 (sécurisé)
- Forçage du changement à la première connexion

### 5. **Configuration sudo**
- Droits sudo complets pour les membres du groupe
- **Restriction**: La commande `su` est interdite pour la sécurité

### 6. **Messages de bienvenue**
- Création d'un fichier `~/WELCOME.txt` personnalisé
- Affichage automatique à chaque connexion bash
- Contient les informations importantes de l'utilisateur

### 7. **Limites de ressources**
- **Quota disque**: 15 GB par utilisateur
- **Limite mémoire**: 20% de la RAM totale
- Configuration via `/etc/security/limits.conf` et quotas système

### 8. **Logging complet**
- Fichier log: `user_creation_YYYYMMDD_HHMMSS.log`
- Enregistrement de chaque opération
- Timestamps précis
- Niveaux: INFO, WARNING, ERROR, SUCCESS

## 📊 Exemple de sortie

```
[2025-12-15 14:30:22] [INFO] ╔════════════════════════════════════════════════════════════╗
[2025-12-15 14:30:22] [INFO] ║     Script de création d'utilisateurs Linux              ║
[2025-12-15 14:30:22] [INFO] ║     Groupe: students-inf-361                            ║
[2025-12-15 14:30:22] [SUCCESS] Prérequis vérifiés
[2025-12-15 14:30:22] [SUCCESS] Groupe students-inf-361 créé
[2025-12-15 14:30:22] [SUCCESS] Configuration sudoers complétée
[2025-12-15 14:30:23] [SUCCESS] Utilisateur alice créé
[2025-12-15 14:30:24] [SUCCESS] Utilisateur bob créé
...
[2025-12-15 14:30:45] [INFO] Traitement terminé: 5 utilisateurs créés, 0 échoués
```

## 🔐 Sécurité

1. **Vérification root**: Le script nécessite les privilèges root
2. **Hachage SHA-512**: Mots de passe sécurisés
3. **Changement obligatoire**: Forcé à la première connexion
4. **Restriction su**: Empêche le switch user pour les étudiants
5. **Logging**: Traçabilité complète de toutes les opérations

## ⚠️ Points importants

- Le script doit être exécuté avec `sudo`
- Un fichier log est créé pour chaque exécution
- Les utilisateurs existants sont ignorés avec un avertissement
- En cas d'erreur d'installation de shell, bash est utilisé par défaut
- Les quotas disque nécessitent que le système de quotas soit activé

## 🛠️ Dépannage

### Le script demande le mot de passe sudo
```bash
sudo ./create_users.sh
```

### Erreur "Fichier users.txt introuvable"
- Vérifiez que `users.txt` est dans le même dossier que le script
- Vérifiez le chemin d'exécution

### Les utilisateurs ne sont pas créés
- Consultez le fichier log (`user_creation_*.log`)
- Vérifiez que le format du fichier `users.txt` est correct
- Vérifiez les permissions

### Quota disque ne fonctionne pas
```bash
# Installer et activer les quotas
sudo apt-get install quota quotatool
sudo quotacheck -cug /home
sudo quotaon -a /home
```

## 📝 Logs d'exécution

Chaque exécution du script génère un fichier log avec le format:
```
user_creation_YYYYMMDD_HHMMSS.log
```

Exemple: `user_creation_20251215_143022.log`

Consultez ce fichier pour voir toutes les opérations réalisées.

