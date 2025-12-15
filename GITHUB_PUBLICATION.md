# 🚀 PROCHAINES ÉTAPES - PUBLICATION SUR GITHUB

Votre TP est maintenant prêt à être poussé sur GitHub! Suivez ces étapes:

## 📋 Checklist avant de pousser

- ✅ Tous les fichiers créés
- ✅ Documentation complète
- ✅ Scripts testés et exécutables
- ✅ Git initialisé et premier commit effectué

## 🔑 Instructions pour pousser sur GitHub

### 1️⃣ Créer un nouveau repository sur GitHub

1. Allez sur https://github.com/new
2. **Repository name**: `TP-automatisation-users-linux` (ou le nom que vous préférez)
3. **Description**: "TP Système - Automatisation de création d'utilisateurs Linux avec Bash, Ansible et Terraform"
4. **Visibility**: Public (pour que le prof puisse accéder)
5. **Ne cochez PAS**: "Add a README file" (vous en avez déjà un)
6. Cliquez sur "Create repository"

### 2️⃣ Ajouter l'URL du repository distant

Remplacez `USERNAME` par votre nom d'utilisateur GitHub:

```bash
cd /home/daniel/Bureau/TP_syst
git remote add origin https://github.com/USERNAME/TP-automatisation-users-linux.git
```

**Ou avec SSH** (si vous avez configuré les clés SSH):
```bash
git remote add origin git@github.com:USERNAME/TP-automatisation-users-linux.git
```

### 3️⃣ Renommer la branche (optionnel mais recommandé)

```bash
git branch -M main
```

### 4️⃣ Pousser le code sur GitHub

```bash
git push -u origin main
```

Vous serez peut-être demandé de vous authentifier avec vos credentials GitHub.

### 5️⃣ Vérifier le push

Allez sur votre repository GitHub et vérifiez que tous les fichiers sont présents:
- https://github.com/USERNAME/TP-automatisation-users-linux

## 🔐 Si vous utilisez SSH

Si vous avez configuré les clés SSH, vous pouvez pusher sans entrer le mot de passe:

```bash
# Vérifier la clé SSH
ssh-keyscan github.com >> ~/.ssh/known_hosts

# Ajouter la clé à l'agent SSH
ssh-add ~/.ssh/id_rsa

# Puis pousser
git push -u origin main
```

## 📝 Commandes complètes (copier-coller)

```bash
# Configuration initiale
cd /home/daniel/Bureau/TP_syst

# Remplacez USERNAME par votre nom d'utilisateur GitHub
git remote add origin https://github.com/USERNAME/TP-automatisation-users-linux.git

# Renommer en main (optionnel)
git branch -M main

# Pousser
git push -u origin main
```

## ✨ Après la publication

Voici ce que vous pourrez faire:

### Partager le lien avec votre prof
```
https://github.com/USERNAME/TP-automatisation-users-linux
```

### Continuer à développer
```bash
# Faire des modifications
nano part1/create_users.sh

# Créer un nouveau commit
git add .
git commit -m "Amélioration: [décrire les changements]"

# Pousser
git push
```

### Voir l'historique
```bash
git log --oneline --all
```

## ❓ Dépannage

### Erreur: "Remote origin already exists"
```bash
git remote remove origin
git remote add origin https://github.com/USERNAME/TP-automatisation-users-linux.git
```

### Erreur d'authentification
```bash
# Utiliser HTTPS avec token GitHub
git config --global credential.helper store

# Puis pousser (vous serez demandé le token une fois)
git push -u origin main
```

### Vérifier la configuration remote
```bash
git remote -v
```

### Voir les branches
```bash
git branch -a
```

## 🎯 Format final du lien à envoyer au prof

Une fois publié sur GitHub, le lien sera:
```
https://github.com/VOTRE_USERNAME/TP-automatisation-users-linux
```

**Exemple**:
```
https://github.com/aristide-kamgaing/TP-automatisation-users-linux
```

## 💡 Conseils

1. **Utilisez HTTPS** si vous avez du mal avec SSH
2. **Rendez le repo PUBLIC** pour que le prof puisse y accéder
3. **Incluez le lien** GitHub dans votre rendu TP
4. **Testez l'accès** en vous déconnectant de GitHub et en réaccédant au repo (vérifier qu'il est bien public)

## 📚 Ressources

- [Documentation GitHub](https://docs.github.com)
- [Git Documentation](https://git-scm.com/doc)
- [Comment générer un token GitHub](https://github.com/settings/tokens)

---

**Bon courage pour la publication! 🎉**
