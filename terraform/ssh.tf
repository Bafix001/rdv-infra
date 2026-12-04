resource "hcloud_ssh_key" "perso" {
  name       = "perso"
  public_key = trimspace(file("${path.module}/cles-ssh/perso.pub"))
}