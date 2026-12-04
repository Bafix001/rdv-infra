# Pare-feu de production, géré par Hetzner, en amont du serveur.
# Liste blanche : seul le trafic entrant décrit ici est autorisé.
# Aucune règle sortante : tout le trafic sortant reste autorisé.
resource "hcloud_firewall" "prod" {
  name = "prod-firewall"

  # Accès d'administration (toi, Ansible, plus tard la CI).
  # Protégé par clé SSH et fail2ban.
  rule {
    description = "SSH"
    direction   = "in"
    protocol    = "tcp"
    port        = "22"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

  # Challenge HTTP-01 de Let's Encrypt, et redirection vers HTTPS.
  rule {
    description = "HTTP"
    direction   = "in"
    protocol    = "tcp"
    port        = "80"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

  # Trafic de l'API, reçu par Traefik.
  rule {
    description = "HTTPS"
    direction   = "in"
    protocol    = "tcp"
    port        = "443"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

  # Ping, pour le diagnostic. ICMP n'a pas de port.
  rule {
    description = "ICMP (ping)"
    direction   = "in"
    protocol    = "icmp"
    source_ips  = ["0.0.0.0/0", "::/0"]
  }

}

# Attache le pare-feu au serveur de production.
# Les références (….id) évitent d'écrire les numéros à la main,
# et indiquent à Terraform qu'il faut les deux ressources avant de les relier.
resource "hcloud_firewall_attachment" "prod" {
  firewall_id = hcloud_firewall.prod.id
  server_ids  = [hcloud_server.prod.id]
}