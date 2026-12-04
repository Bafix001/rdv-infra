# Serveur de production existant (créé à la main avant ce dépôt),
# adopté par Terraform via le bloc import de imports.tf.
resource "hcloud_server" "prod" {
  name        = "prod-vps-01"
  server_type = "cpx22"
  location    = "fsn1"
  image       = "ubuntu-26.04"

  lifecycle {
    # Ceinture de sécurité : Terraform refuse tout plan qui détruirait ce serveur.
    prevent_destroy = true

    # Ces attributs ne servent qu'à la création du serveur.
    # Les comparer à nouveau pourrait forcer un remplacement : on les ignore.
    ignore_changes = [image, ssh_keys]
  }
}