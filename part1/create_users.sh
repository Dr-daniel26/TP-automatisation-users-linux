#!/bin/bash

################################################################################
# Script de création automatique d'utilisateurs Linux
# Nom: create_users.sh
# Description: Automatise la création d'utilisateurs avec configuration SSH,
#              limite de ressources, et personnalisation
# Auteur: Aristide Kamgaing
# Date: Décembre 2025
################################################################################

set -e  # Quitter en cas d'erreur

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
GROUP_NAME="${1:-students-inf-361}"
USERS_FILE="users.txt"
LOG_FILE="user_creation_$(date +%Y%m%d_%H%M%S).log"
SHELLS_AVAILABLE=("/bin/bash" "/bin/zsh" "/bin/sh" "/bin/tcsh" "/bin/ksh")

################################################################################
# Fonctions utilitaires
################################################################################

# Fonction de logging
log() {
    local level=$1
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[${timestamp}] [${level}] ${message}" >> "${LOG_FILE}"
    echo -e "${BLUE}[${timestamp}]${NC} [${level}] ${message}"
}

# Fonction d'erreur
error() {
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[${timestamp}] [ERROR] ${message}" >> "${LOG_FILE}"
    echo -e "${RED}[ERROR]${NC} ${message}"
}

# Fonction de succès
success() {
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[${timestamp}] [SUCCESS] ${message}" >> "${LOG_FILE}"
    echo -e "${GREEN}[SUCCESS]${NC} ${message}"
}

# Fonction d'avertissement
warning() {
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[${timestamp}] [WARNING] ${message}" >> "${LOG_FILE}"
    echo -e "${YELLOW}[WARNING]${NC} ${message}"
}

################################################################################
# Vérifications préalables
################################################################################

verify_prerequisites() {
    log "INFO" "Vérification des prérequis..."
    
    # Vérifier que le script est exécuté en tant que root
    if [[ $EUID -ne 0 ]]; then
        error "Ce script doit être exécuté en tant que root!"
        exit 1
    fi
    
    # Vérifier l'existence du fichier users.txt
    if [[ ! -f "$USERS_FILE" ]]; then
        error "Fichier $USERS_FILE introuvable!"
        exit 1
    fi
    
    # Vérifier que le fichier n'est pas vide
    if [[ ! -s "$USERS_FILE" ]]; then
        error "Fichier $USERS_FILE vide!"
        exit 1
    fi
    
    success "Prérequis vérifiés"
}

################################################################################
# Gestion des groupes
################################################################################

create_group() {
    log "INFO" "Création du groupe $GROUP_NAME..."
    
    if id -g "$GROUP_NAME" &>/dev/null; then
        warning "Le groupe $GROUP_NAME existe déjà"
    else
        if groupadd "$GROUP_NAME"; then
            success "Groupe $GROUP_NAME créé"
        else
            error "Impossible de créer le groupe $GROUP_NAME"
            exit 1
        fi
    fi
}

configure_sudoers() {
    log "INFO" "Configuration des droits sudo pour $GROUP_NAME..."
    
    # Empêcher l'usage de la commande 'su' pour les membres du groupe
    cat >> /etc/sudoers.d/10-students-inf-361 <<EOF
# Autoriser sudo sans mot de passe pour le groupe students-inf-361
%${GROUP_NAME} ALL=(ALL) NOPASSWD: ALL

# Empêcher l'usage de la commande 'su'
%${GROUP_NAME} ALL=(ALL) !ALL, !/bin/su
EOF
    
    chmod 440 /etc/sudoers.d/10-students-inf-361
    success "Configuration sudoers complétée"
}

################################################################################
# Gestion des shells
################################################################################

verify_shell() {
    local shell=$1
    
    # Vérifier si le shell existe
    if [[ -x "$shell" ]]; then
        echo "$shell"
        return 0
    fi
    
    # Essayer d'installer le shell
    log "INFO" "Installation de $shell..."
    
    case "$shell" in
        /bin/zsh)
            if apt-get update && apt-get install -y zsh; then
                success "zsh installé avec succès"
                echo "$shell"
                return 0
            fi
            ;;
        /bin/ksh)
            if apt-get update && apt-get install -y ksh; then
                success "ksh installé avec succès"
                echo "$shell"
                return 0
            fi
            ;;
        /bin/tcsh)
            if apt-get update && apt-get install -y tcsh; then
                success "tcsh installé avec succès"
                echo "$shell"
                return 0
            fi
            ;;
    esac
    
    warning "Impossible d'installer $shell, utilisation de /bin/bash"
    echo "/bin/bash"
    return 1
}

################################################################################
# Création d'utilisateurs
################################################################################

create_user() {
    local username=$1
    local password=$2
    local fullname=$3
    local phone=$4
    local email=$5
    local preferred_shell=$6
    
    log "INFO" "Création de l'utilisateur: $username"
    
    # Vérifier si l'utilisateur existe déjà
    if id "$username" &>/dev/null; then
        warning "L'utilisateur $username existe déjà, passage..."
        return 1
    fi
    
    # Vérifier et corriger le shell
    local final_shell=$(verify_shell "$preferred_shell")
    
    # Créer l'utilisateur
    useradd \
        -m \
        -s "$final_shell" \
        -c "$fullname,Phone: $phone,Email: $email" \
        -G "$GROUP_NAME" \
        "$username"
    
    if [[ $? -eq 0 ]]; then
        success "Utilisateur $username créé"
    else
        error "Impossible de créer l'utilisateur $username"
        return 1
    fi
    
    # Définir le mot de passe (haché en SHA-512)
    set_user_password "$username" "$password"
    
    # Configurer les fichiers utilisateur
    setup_user_home "$username" "$email"
    
    # Configurer les limites de ressources
    configure_user_limits "$username"
    
    # Forcer le changement de mot de passe à la première connexion
    chage -d 0 "$username"
    log "INFO" "Changement de mot de passe forcé pour $username"
}

################################################################################
# Gestion des mots de passe
################################################################################

set_user_password() {
    local username=$1
    local password=$2
    
    log "INFO" "Définition du mot de passe pour $username..."
    
    # Hasher le mot de passe en SHA-512
    local hashed_password=$(openssl passwd -6 "$password")
    
    # Définir le mot de passe
    usermod -p "$hashed_password" "$username"
    
    success "Mot de passe défini pour $username (SHA-512)"
}

################################################################################
# Configuration du répertoire personnel
################################################################################

setup_user_home() {
    local username=$1
    local email=$2
    local home_dir="/home/$username"
    
    log "INFO" "Configuration du répertoire personnel de $username..."
    
    # Créer le fichier WELCOME.txt
    cat > "$home_dir/WELCOME.txt" <<EOF
╔════════════════════════════════════════════════════════════╗
║          Bienvenue, $(printf "%-46s" "$username")║
╚════════════════════════════════════════════════════════════╝

Cher(e) $username,

Bienvenue sur le serveur! Voici vos informations:
- Email: $email
- Répertoire personnel: $home_dir
- Groupe: $GROUP_NAME

Informations importantes:
1. Veuillez changer votre mot de passe à la première connexion
2. Votre quota disque est limité à 15 GB
3. L'utilisation mémoire est limitée à 20% de la RAM totale
4. Vous avez les droits sudo, mais 'su' est interdit pour votre groupe

Pour toute assistance, contactez l'administrateur système.

Bon travail!
════════════════════════════════════════════════════════════
EOF
    
    # Ajouter l'affichage du WELCOME.txt dans .bashrc
    if [[ -f "$home_dir/.bashrc" ]]; then
        if ! grep -q "WELCOME.txt" "$home_dir/.bashrc"; then
            cat >> "$home_dir/.bashrc" <<'EOF'

# Afficher le message de bienvenue
if [[ -f ~/WELCOME.txt ]]; then
    cat ~/WELCOME.txt
fi
EOF
        fi
    fi
    
    # Fixer les permissions
    chown "$username:$username" "$home_dir/WELCOME.txt"
    chmod 644 "$home_dir/WELCOME.txt"
    
    success "Fichier WELCOME.txt configuré pour $username"
}

################################################################################
# Configuration des limites de ressources
################################################################################

configure_user_limits() {
    local username=$1
    
    log "INFO" "Configuration des limites de ressources pour $username..."
    
    # Configuration du quota disque (15 GB)
    # Note: Nécessite que le quota soit activé sur le système
    if command -v setquota &> /dev/null; then
        # 15 GB = 15728640 KB
        setquota -u "$username" 0 15728640 0 0 -a
        success "Quota disque défini à 15 GB pour $username"
    else
        warning "L'outil quota n'est pas disponible, installation recommandée"
    fi
    
    # Configuration des limites de mémoire (20% de la RAM)
    # Ajouter à /etc/security/limits.conf
    cat >> /etc/security/limits.conf <<EOF
# Limites pour $username
$username hard memlock 20%
$username soft memlock 20%
EOF
    
    log "INFO" "Limites de mémoire configurées pour $username"
}

################################################################################
# Traitement du fichier users.txt
################################################################################

process_users_file() {
    log "INFO" "Traitement du fichier $USERS_FILE..."
    
    local line_number=0
    local users_created=0
    local users_failed=0
    
    while IFS=';' read -r username password fullname phone email shell; do
        line_number=$((line_number + 1))
        
        # Ignorer les lignes vides et les commentaires
        [[ -z "$username" ]] && continue
        [[ "$username" =~ ^# ]] && continue
        
        # Nettoyer les espaces
        username=$(echo "$username" | xargs)
        password=$(echo "$password" | xargs)
        fullname=$(echo "$fullname" | xargs)
        phone=$(echo "$phone" | xargs)
        email=$(echo "$email" | xargs)
        shell=$(echo "$shell" | xargs)
        
        log "INFO" "Traitement de la ligne $line_number: $username"
        
        if create_user "$username" "$password" "$fullname" "$phone" "$email" "$shell"; then
            users_created=$((users_created + 1))
        else
            users_failed=$((users_failed + 1))
        fi
        
    done < "$USERS_FILE"
    
    log "INFO" "Traitement terminé: $users_created utilisateurs créés, $users_failed échoués"
}

################################################################################
# Programme principal
################################################################################

main() {
    log "INFO" "╔════════════════════════════════════════════════════════════╗"
    log "INFO" "║     Script de création d'utilisateurs Linux              ║"
    log "INFO" "║     Groupe: $GROUP_NAME                            ║"
    log "INFO" "║     Fichier de log: $LOG_FILE        ║"
    log "INFO" "╚════════════════════════════════════════════════════════════╝"
    
    verify_prerequisites
    create_group
    configure_sudoers
    process_users_file
    
    log "INFO" "╔════════════════════════════════════════════════════════════╗"
    log "INFO" "║                 Exécution terminée                         ║"
    log "INFO" "║         Consultez le fichier log pour les détails         ║"
    log "INFO" "╚════════════════════════════════════════════════════════════╝"
    
    success "Script terminé avec succès!"
}

# Exécuter le programme principal
main "$@"
