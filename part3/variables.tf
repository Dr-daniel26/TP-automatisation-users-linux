# Variables Terraform pour la création d'utilisateurs

variable "script_path" {
  description = "Chemin vers le script create_users.sh"
  type        = string
  default     = "../part1/create_users.sh"
  
  validation {
    condition     = endswith(var.script_path, ".sh")
    error_message = "Le chemin doit pointé vers un fichier .sh"
  }
}

variable "users_file_path" {
  description = "Chemin vers le fichier users.txt ou users.csv"
  type        = string
  default     = "../part1/users.txt"
}

variable "group_name" {
  description = "Nom du groupe à créer pour les utilisateurs"
  type        = string
  default     = "students-inf-361"
  
  validation {
    condition     = can(regex("^[a-z0-9-_]{3,32}$", var.group_name))
    error_message = "Le nom du groupe doit contenir entre 3 et 32 caractères (lettres minuscules, chiffres, tirets, underscores)"
  }
}

variable "disk_quota_gb" {
  description = "Quota disque par utilisateur en Go"
  type        = number
  default     = 15
  
  validation {
    condition     = var.disk_quota_gb > 0 && var.disk_quota_gb <= 1000
    error_message = "Le quota disque doit être entre 1 et 1000 Go"
  }
}

variable "memory_limit_percent" {
  description = "Limite mémoire par utilisateur en pourcentage de la RAM"
  type        = number
  default     = 20
  
  validation {
    condition     = var.memory_limit_percent > 0 && var.memory_limit_percent <= 100
    error_message = "La limite mémoire doit être entre 1 et 100%"
  }
}

variable "environment" {
  description = "Environnement de déploiement"
  type        = string
  default     = "production"
  
  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "L'environnement doit être: development, staging ou production"
  }
}

variable "tags" {
  description = "Tags pour le projet"
  type        = map(string)
  default = {
    Project     = "TP-Syst"
    Environment = "Production"
    Managed_By  = "Terraform"
    Author      = "Aristide Kamgaing"
  }
}
