# Ressources créées avant ce dépôt, adoptées par Terraform.

# Clé SSH "perso", déjà enregistrée chez Hetzner.
import {
  to = hcloud_ssh_key.perso
  id = "116551298"
}

# Serveur de production prod-vps-01.
import {
  to = hcloud_server.prod
  id = "159644553"
}