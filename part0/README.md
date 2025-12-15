# Partie 0 : Procédure de modification du serveur SSH

## 1. Procédure correcte pour modifier la configuration du service SSH

### Étapes à suivre:

1. **Faire une sauvegarde du fichier de configuration**
   ```bash
   sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
   ```

2. **Éditer le fichier de configuration**
   ```bash
   sudo nano /etc/ssh/sshd_config
   # ou
   sudo vim /etc/ssh/sshd_config
   ```

3. **Effectuer les modifications nécessaires**
   - Modifier les paramètres selon les besoins de sécurité

4. **Vérifier la syntaxe du fichier de configuration**
   ```bash
   sudo sshd -t
   ```
   Cette commande vérifie que la configuration est correcte sans redémarrer le service.

5. **Redémarrer le service SSH**
   ```bash
   sudo systemctl restart ssh
   # ou
   sudo service ssh restart
   # ou (sur certains systèmes)
   sudo systemctl restart sshd
   ```

6. **Vérifier que SSH est bien actif**
   ```bash
   sudo systemctl status ssh
   ```

---

## 2. Principal risque encouru si cette procédure n'est pas respectée

**Le risque principal est le verrouillage du serveur SSH!**

Si vous redémarrez SSH sans vérifier la syntaxe du fichier de configuration:
- SSH peut refuser de démarrer
- Vous perdrez l'accès à distance au serveur
- Vous ne pourrez plus vous connecter via SSH
- En cas d'erreur, vous seriez obligé d'accéder au serveur physiquement ou via une console VPS pour corriger

**Exemple de scénario catastrophique:**
- Configuration erronée → `sshd -t` échoue (mais pas exécuté)
- SSH redémarré → Service refuse de démarrer
- Accès SSH perdu → Locked out du serveur!

**Solution en cas d'erreur:** C'est pourquoi la sauvegarde et la vérification sont cruciales.

---

## 3. Cinq paramètres de sécurité SSH essentiels à modifier

### 1. **Port (Changer le port par défaut)**
```bash
Port 2222
```
**Justification:**
- Le port 22 est la cible des attaques de force brute automatisées
- Changer le port réduit drastiquement les tentatives d'accès non autorisées
- Les bots scanners n'attaqueront pas un port non-standard

### 2. **PermitRootLogin (Désactiver l'accès root direct)**
```bash
PermitRootLogin no
```
**Justification:**
- Le root est le compte le plus visé
- Forcer l'utilisation de sudo + compte utilisateur ajoute une couche de sécurité
- Crée un audit trail (traçabilité) des actions administrateur
- Empêche les attaques brute-force directes sur le compte root

### 3. **PasswordAuthentication (Utiliser uniquement les clés SSH)**
```bash
PasswordAuthentication no
```
**Justification:**
- L'authentification par clé est cryptographiquement beaucoup plus sûre
- Élimine les attaques de force brute sur les mots de passe
- Les clés privées ne sont jamais envoyées sur le réseau
- Impossible de deviner une clé cryptographique de 4096 bits

### 4. **MaxAuthTries (Limiter les tentatives de connexion)**
```bash
MaxAuthTries 3
```
**Justification:**
- Limite les attaques brute-force
- Après 3 tentatives échouées, la connexion est fermée
- Réduit la fenêtre d'opportunité pour les attaquants
- Complément idéal avec fail2ban pour bannir après X tentatives

### 5. **X11Forwarding (Désactiver la redirection X11)**
```bash
X11Forwarding no
```
**Justification:**
- X11 peut être exploité pour exécuter des applications graphiques malveillantes
- Réduit la surface d'attaque
- Si les utilisateurs n'en ont pas besoin, c'est une sécurité supplémentaire
- Évite les fuites de données via le display X11

---

## Fichier de configuration SSH recommandé (snippet de sécurité)

```bash
# Port
Port 2222

# Authentification
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3

# Sécurité supplémentaire
X11Forwarding no
PrintMotd no
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/openssh/sftp-server

# Timeouts
ClientAliveInterval 300
ClientAliveCountMax 2

# Logging
SyslogFacility AUTH
LogLevel INFO
```

---

## Résumé de la procédure sécurisée

| Étape | Commande | Raison |
|-------|----------|--------|
| 1. Sauvegarde | `cp /etc/ssh/sshd_config ...backup` | Pouvoir revenir en cas d'erreur |
| 2. Édition | `nano /etc/ssh/sshd_config` | Effectuer les changements |
| 3. Vérification | `sshd -t` | **CRITIQUE** - Vérifier la syntaxe |
| 4. Redémarrage | `systemctl restart ssh` | Appliquer les modifications |
| 5. Vérification finale | `systemctl status ssh` | S'assurer que tout fonctionne |

