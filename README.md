# TP Système : Automatisation de Création d'Utilisateurs Linux

![Badge](https://img.shields.io/badge/Status-Complete-brightgreen)
![License](https://img.shields.io/badge/License-MIT-blue)
![Version](https://img.shields.io/badge/Version-1.0-blue)

## 🎯 Objectif

Ce TP enseigne l'automatisation de la création d'utilisateurs Linux à grande échelle en utilisant plusieurs technologies modernes :
- **Scripts Bash** pour l'automatisation locale
- **Ansible** pour la gestion distante
- **Terraform** pour l'Infrastructure-as-Code
- **Git** pour la gestion de version

## 📚 Structure du projet

```
TP_syst/
├── part0/                      # Partie 0: SSH et Sécurité
│   └── README.md              # Procédures SSH et paramètres de sécurité
│
├── part1/                      # Partie 1: Script Bash
│   ├── create_users.sh        # Script principal
│   ├── users.txt              # Données utilisateurs
│   ├── README.md              # Documentation
│   └── user_creation_*.log    # Logs d'exécution (générés)
│
├── part2/                      # Partie 2: Playbook Ansible
│   ├── create_users.yml       # Playbook principal
│   ├── inventory.ini          # Inventaire Ansible
│   ├── users.csv              # Données utilisateurs (format CSV)
│   ├── sudoers.j2             # Template sudoers
│   ├── welcome.txt.j2         # Template WELCOME.txt
│   ├── welcome_email.txt.j2   # Template email
│   └── README.md              # Documentation
│
├── part3/                      # Partie 3: Terraform
│   ├── main.tf                # Configuration principale
│   ├── variables.tf           # Variables et validations
│   ├── outputs.tf             # Sorties du plan
│   ├── terraform.tfvars.example  # Exemple de variables
│   ├── .gitignore             # Fichiers à ignorer
│   ├── .terraform/            # Dossier Terraform (ignoré)
│   ├── terraform.tfstate      # État Terraform (ignoré)
│   └── README.md              # Documentation
│
├── .gitignore                 # Fichiers à ignorer globalement
├── README.md                  # Cette documentation
└── LICENSE                    # Licence du projet
```

## 🚀 Démarrage rapide

### Prérequis globaux

```bash
# Mettre à jour les packages
sudo apt-get update && sudo apt-get upgrade -y

# Installer Git
sudo apt-get install -y git

# Installer sudo, openssh et autres essentiels
sudo apt-get install -y sudo openssh-server openssh-client
```

### Partie 0 : Documentation SSH

Consultez la documentation de sécurité :
```bash
cat part0/README.md
```

Topics couverts:
- Procédure correcte de modification SSH
- Risques de mauvaise configuration
- 5 paramètres de sécurité essentiels

### Partie 1 : Script Bash

```bash
# Aller dans le dossier
cd part1

# Rendre le script exécutable
chmod +x create_users.sh

# Exécuter avec permissions root
sudo ./create_users.sh

# Ou avec un groupe personnalisé
sudo ./create_users.sh mon-groupe-custom

# Vérifier les logs
tail user_creation_*.log
```

**Fichiers utilisateurs**: Éditez `users.txt` avec le format:
```
username;password;full_name;phone;email;shell
```

### Partie 2 : Ansible

```bash
# Aller dans le dossier
cd part2

# Installer Ansible
sudo apt-get install -y ansible

# Vérifier la connexion
ansible -i inventory.ini servers -m ping

# Exécuter le playbook
ansible-playbook -i inventory.ini create_users.yml

# Ou sur un serveur spécifique
ansible-playbook -i inventory.ini create_users.yml --limit localhost
```

**Éditer l'inventaire**: Modifiez `inventory.ini` pour vos serveurs
```ini
[servers]
server1 ansible_host=192.168.1.10 ansible_user=root
localhost ansible_connection=local
```

### Partie 3 : Terraform

```bash
# Aller dans le dossier
cd part3

# Initialiser Terraform
terraform init

# Vérifier le plan
terraform plan

# Appliquer
terraform apply
```

## 📋 Format des données utilisateurs

### Partie 1 & Terraform (users.txt - Bash)
```
alice;Password123!;Alice Johnson;+237123456789;alice@example.com;/bin/bash
bob;SecurePass456;Bob Smith;+237123456790;bob@example.com;/bin/zsh
```

### Partie 2 (users.csv - Ansible)
```
username;password;full_name;phone;email;shell
charlie;MyPassword789;Charlie Brown;+237123456791;charlie@example.com;/bin/bash
```

## ✨ Fonctionnalités implémentées

### ✅ Création d'utilisateurs
- [x] Création avec nom d'utilisateur personnalisé
- [x] Nom complet, téléphone, email stockés dans les commentaires
- [x] Shell préféré (vérification et installation)
- [x] Répertoires personnels automatiques

### ✅ Gestion de groupe
- [x] Création automatique du groupe `students-inf-361`
- [x] Ajout de tous les utilisateurs au groupe
- [x] Configuration sudoers avec droits sudo
- [x] Restriction de la commande `su`

### ✅ Sécurité
- [x] Mots de passe hachés en SHA-512
- [x] Forçage du changement à la première connexion
- [x] Authentification SSH configurée
- [x] Logging de toutes les opérations

### ✅ Environnement utilisateur
- [x] Fichier WELCOME.txt personnalisé
- [x] Affichage automatique à chaque connexion
- [x] Configuration d'environnement customisée

### ✅ Limites de ressources
- [x] Quota disque: 15 GB par utilisateur
- [x] Limite mémoire: 20% de la RAM
- [x] Configuration via quotas système et limits.conf

### ✅ Automatisation avancée
- [x] Script Bash robuste avec gestion d'erreurs
- [x] Playbook Ansible avec templates
- [x] Envoi d'emails personnalisés (Ansible)
- [x] Infrastructure-as-Code avec Terraform
- [x] Logging complet des opérations

## 🔐 Sécurité

L'implémentation met l'accent sur:
- ✅ Vérification des permissions (root uniquement)
- ✅ Hachage des mots de passe (SHA-512)
- ✅ Restriction des commandes dangereuses (`su`)
- ✅ Droits sudo configurés correctement
- ✅ Audit trail complet via logging
- ✅ Validation des inputs

## 📊 Logs et Monitoring

### Logs du script Bash
```bash
# Les logs sont créés dans part1/
ls -la part1/user_creation_*.log

# Format du nom: user_creation_YYYYMMDD_HHMMSS.log
# Exemple: user_creation_20251215_143022.log

# Consulter les logs
tail -f part1/user_creation_*.log
```

### Logs Ansible
```bash
# Historique dans /var/log/
grep ansible /var/log/syslog

# Ou forcer le logging
ANSIBLE_LOG_PATH=./ansible.log ansible-playbook ...
```

## 🛠️ Dépannage

### Script Bash
```bash
# Vérifier que le script est exécutable
ls -l part1/create_users.sh

# Vérifier les permissions
sudo -l

# Consulter les logs
tail -50 part1/user_creation_*.log
```

### Ansible
```bash
# Tester la connectivité
ansible -i part2/inventory.ini all -m ping

# Validité du playbook
ansible-playbook --syntax-check part2/create_users.yml

# Mode verbose
ansible-playbook -i part2/inventory.ini part2/create_users.yml -vvv
```

### Terraform
```bash
# Valider la configuration
terraform validate

# Voir le plan en détail
terraform plan -no-color

# Logs détaillés
TF_LOG=DEBUG terraform plan
```

## 📦 Dépendances

### Globales
- Git
- Sudo
- OpenSSH

### Partie 1 (Bash)
- Bash >= 4.0
- openssl (pour le hachage des mots de passe)
- useradd, groupadd, usermod (utils-linux)
- quota (optionnel)

### Partie 2 (Ansible)
- Ansible >= 2.9
- Python 3.6+
- Accès SSH aux serveurs

### Partie 3 (Terraform)
- Terraform >= 1.0
- Bash (pour provisioners)

## 🔄 Workflow recommandé

1. **Développement local**
   ```bash
   cd part1
   sudo ./create_users.sh
   ```

2. **Test sur serveurs distants**
   ```bash
   cd part2
   ansible-playbook -i inventory.ini create_users.yml --check
   ansible-playbook -i inventory.ini create_users.yml
   ```

3. **Déploiement automatisé**
   ```bash
   cd part3
   terraform plan
   terraform apply
   ```

## 📝 Commandes utiles

```bash
# Vérifier les utilisateurs créés
cat /etc/passwd | grep students-

# Voir les membres du groupe
getent group students-inf-361

# Vérifier les limites
getent shadow | grep alice

# Voir les quotas
quota -u alice

# Vérifier les logs
journalctl -u sshd

# Tester une connexion SSH
ssh -v username@server

# Vérifier l'accès sudo
sudo -l -U username
```

## 📚 Ressources utiles

- [Bash Scripting Guide](https://www.gnu.org/software/bash/manual/)
- [Ansible Documentation](https://docs.ansible.com/)
- [Terraform Documentation](https://www.terraform.io/docs)
- [Linux User Management](https://linux.die.net/man/8/useradd)
- [SSH Configuration](https://man.openbsd.org/sshd_config)

## 🎓 Compétences développées

Après ce TP, vous maîtriserez:
1. ✅ Développement de scripts Bash robustes
2. ✅ Création et gestion des utilisateurs/groupes Linux
3. ✅ Gestion des permissions et restrictions d'accès
4. ✅ Durcissement et configuration du service SSH
5. ✅ Gestion des ressources système (quotas, limits)
6. ✅ Personnalisation d'environnements utilisateur
7. ✅ Automatisation avec Ansible
8. ✅ Infrastructure-as-Code avec Terraform
9. ✅ Documentation technique et organisation

## 📄 Licence

Ce projet est sous license MIT. Voir le fichier LICENSE pour plus de détails.

## 👤 Auteur

- **Nom**: Aristide Kamgaing
- **Email**: aristide.kamgaing@facsciences-uy1.cm
- **Université**: Faculté des Sciences, Université de Yaoundé 1
- **Cours**: INF 361 - Systèmes d'exploitation

## 📞 Support

Pour toute question ou problème:
- Consultez la documentation de chaque partie (README.md)
- Vérifiez les fichiers logs
- Consultez les ressources en ligne

---

**Dernière mise à jour**: 15 Décembre 2025
**Version**: 1.0
**État**: Production
