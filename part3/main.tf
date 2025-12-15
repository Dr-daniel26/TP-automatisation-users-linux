# Configuration Terraform pour exécution du script de création d'utilisateurs

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

provider "null" {}

# Variables
variable "script_path" {
  description = "Chemin du script create_users.sh"
  type        = string
  default     = "./create_users.sh"
}

variable "users_file_path" {
  description = "Chemin du fichier users.txt"
  type        = string
  default     = "./users.txt"
}

variable "group_name" {
  description = "Nom du groupe d'étudiants"
  type        = string
  default     = "students-inf-361"
}

# Ressource pour vérifier l'existence du script
resource "null_resource" "verify_script" {
  triggers = {
    script_path = var.script_path
  }

  provisioner "local-exec" {
    command = "test -f ${var.script_path} && echo 'Script trouvé' || (echo 'Script introuvable' && exit 1)"
  }
}

# Ressource pour rendre le script exécutable
resource "null_resource" "make_executable" {
  depends_on = [null_resource.verify_script]

  provisioner "local-exec" {
    command = "chmod +x ${var.script_path}"
  }
}

# Ressource pour exécuter le script
resource "null_resource" "run_create_users_script" {
  depends_on = [null_resource.make_executable]

  provisioner "local-exec" {
    command = "cd $(dirname ${var.script_path}) && sudo ./$(basename ${var.script_path}) ${var.group_name}"
  }

  triggers = {
    script_content = filemd5(var.script_path)
    users_content  = filemd5(var.users_file_path)
  }
}

# Output
output "script_execution_message" {
  value = "Le script create_users.sh a été exécuté avec succès"
}

output "group_name" {
  value = var.group_name
}
