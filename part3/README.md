# Partie 3 : Infrastructure-as-Code avec Terraform

## 📋 Description

Cette partie utilise Terraform pour automatiser l'exécution du script de création d'utilisateurs. Terraform permet de gérer l'infrastructure en tant que code et d'automatiser les déploiements à grande échelle.

## 📦 Fichiers

- **main.tf**: Configuration principale Terraform
- **variables.tf**: Définition des variables et validations
- **outputs.tf**: Sorties du plan Terraform
- **terraform.tfvars.example**: Exemple de fichier de variables
- **.gitignore**: Fichiers à ignorer (état, plans, etc.)
- **README.md**: Cette documentation

## 🚀 Installation

### 1. Installer Terraform

**Sur Ubuntu/Debian:**
```bash
wget https://apt.releases.hashicorp.com/gpg
sudo apt-key add gpg
sudo apt-repository "deb https://apt.releases.hashicorp.com $(lsb_release -cs) main"
sudo apt-get update && sudo apt-get install terraform
```

**Sur macOS:**
```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

**Vérifier l'installation:**
```bash
terraform --version
```

### 2. Vérifier les prérequis

- ✅ Terraform >= 1.0
- ✅ Script `create_users.sh` depuis part1
- ✅ Fichier `users.txt` depuis part1
- ✅ Permissions root/sudo

## 🎯 Utilisation

### Initialisation du projet Terraform

```bash
cd part3
terraform init
```

Cela télécharge les providers nécessaires et prépare l'environnement.

### Vérification du plan (dry-run)

```bash
terraform plan
```

Affiche les actions que Terraform va effectuer sans les appliquer.

### Appliquer la configuration

```bash
terraform apply
```

Exécute les actions du plan. Demande une confirmation interactive.

### Appliquer sans confirmation

```bash
terraform apply -auto-approve
```

⚠️ **Attention**: Utilisez uniquement en automatisation.

### Détruire les ressources

```bash
terraform destroy
```

Revient à l'état initial.

## 🔧 Configuration des variables

### Méthode 1: Fichier terraform.tfvars

```bash
# Copier l'exemple
cp terraform.tfvars.example terraform.tfvars

# Éditer avec vos valeurs
nano terraform.tfvars
```

Exemple de contenu:
```hcl
script_path        = "../part1/create_users.sh"
users_file_path    = "../part1/users.txt"
group_name         = "students-inf-361"
disk_quota_gb      = 15
memory_limit_percent = 20
environment        = "production"
```

### Méthode 2: Variables d'environnement

```bash
export TF_VAR_group_name="mon-groupe"
export TF_VAR_disk_quota_gb=20
terraform plan
```

### Méthode 3: Options en ligne de commande

```bash
terraform apply -var="group_name=mon-groupe" -var="disk_quota_gb=20"
```

## 📝 Variables disponibles

| Variable | Type | Défaut | Description |
|----------|------|--------|-------------|
| `script_path` | string | `./create_users.sh` | Chemin du script Bash |
| `users_file_path` | string | `./users.txt` | Chemin du fichier utilisateurs |
| `group_name` | string | `students-inf-361` | Nom du groupe à créer |
| `disk_quota_gb` | number | `15` | Quota disque en Go |
| `memory_limit_percent` | number | `20` | Limite mémoire en % |
| `environment` | string | `production` | Environnement (dev/staging/prod) |
| `tags` | map | voir variables.tf | Tags pour tagging des ressources |

## ✨ Workflow Terraform complet

```bash
# 1. Initialiser le projet
terraform init

# 2. Vérifier la syntaxe
terraform validate

# 3. Afficher le plan
terraform plan

# 4. Afficher le plan avec détails
terraform plan -out=tfplan

# 5. Appliquer le plan
terraform apply tfplan

# 6. Voir l'état actuel
terraform show

# 7. Lister les ressources
terraform state list

# 8. Voir les détails d'une ressource
terraform state show 'null_resource.run_create_users_script'
```

## 🔐 Sécurité

- ✅ Les fichiers d'état sont ignorés (.gitignore)
- ✅ Les tfvars contenant des secrets ne sont pas versionné
- ✅ Validations des variables intégrées
- ✅ Checksums pour détecter les changements

## 📊 Exemple de sortie

```
$ terraform apply

null_resource.verify_script: Creating...
null_resource.verify_script: Provisioners running...
null_resource.verify_script: (local-exec): Invoking local-exec provisioner...
null_resource.verify_script: (local-exec): Script trouvé
null_resource.verify_script: Creation complete after 0s

null_resource.make_executable: Creating...
null_resource.make_executable: Provisioners running...
null_resource.make_executable: (local-exec): Invoking local-exec provisioner...
null_resource.make_executable: Creation complete after 0s

null_resource.run_create_users_script: Creating...
null_resource.run_create_users_script: Provisioners running...
null_resource.run_create_users_script: (local-exec): Invoking local-exec provisioner...
[2025-12-15 14:30:22] [SUCCESS] Prérequis vérifiés
[2025-12-15 14:30:22] [SUCCESS] Groupe students-inf-361 créé
...

Apply complete! Resources: 3 added, 0 changed, 0 destroyed.

Outputs:

execution_status = "Script exécuté avec succès"
group_name = "students-inf-361"
disk_quota = "15 GB"
memory_limit = "20% de la RAM"
environment = "production"
```

## 🛠️ Dépannage

### Erreur: "Provider could not be found"
```bash
terraform init -upgrade
```

### Erreur: "Statefile lock"
```bash
# En dernier recours (attention!)
terraform force-unlock ID
```

### Vérifier la validité de la configuration
```bash
terraform validate
```

### Afficher les variables disponibles
```bash
terraform console
> var.group_name
"students-inf-361"
```

## 📚 Gestion de l'état

### Voir l'état actuel
```bash
terraform state list
terraform state show null_resource.run_create_users_script
```

### Sauvegarder l'état
```bash
terraform state pull > state.backup
```

### Restaurer l'état
```bash
terraform state push state.backup
```

## 🔄 Intégration CI/CD

Exemple pour GitHub Actions:
```yaml
- name: Terraform Init
  run: terraform init

- name: Terraform Plan
  run: terraform plan -out=tfplan

- name: Terraform Apply
  run: terraform apply -input=false tfplan
  if: github.ref == 'refs/heads/main'
```

## 📚 Documentation

- [Documentation Terraform](https://www.terraform.io/docs)
- [Providers disponibles](https://registry.terraform.io/)
- [Terraform CLI](https://www.terraform.io/cli)
- [Best Practices](https://www.terraform.io/docs/cloud/best-practices)

