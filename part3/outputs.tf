# Sorties Terraform

output "execution_status" {
  description = "Status de l'exécution du script"
  value       = "Script exécuté avec succès"
}

output "group_name" {
  description = "Nom du groupe créé"
  value       = var.group_name
}

output "disk_quota" {
  description = "Quota disque par utilisateur"
  value       = "${var.disk_quota_gb} GB"
}

output "memory_limit" {
  description = "Limite mémoire par utilisateur"
  value       = "${var.memory_limit_percent}% de la RAM"
}

output "environment" {
  description = "Environnement de déploiement"
  value       = var.environment
}

output "terraform_version" {
  description = "Version de Terraform utilisée"
  value       = terraform.version
}
