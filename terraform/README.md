# Terraform — ressources Hetzner Cloud

Ce dossier gère les ressources Hetzner Cloud du projet :

| Ressource | Fichier | Origine |
|---|---|---|
| Clé SSH `perso` | `ssh.tf` | importée (existait avant ce dépôt) |
| Serveur `prod-vps-01` (cpx22, fsn1) | `server.tf` | importé, protégé par `prevent_destroy` |
| Pare-feu `prod-firewall` + rattachement au serveur | `firewall.tf` | créé par Terraform |

Ports ouverts en entrée : **22** (SSH), **80** (HTTP, challenge Let's Encrypt), **443** (HTTPS) et ICMP (ping).
PostgreSQL (5432) et l'API Kubernetes (6443) ne sont **pas** exposés : on y accède par SSH.

## Prérequis

- Terraform ≥ 1.14
- Un jeton d'API Hetzner (*Read & Write*), rangé dans le trousseau macOS :

```bash
security add-generic-password -a "$USER" -s hcloud-token -w
```

## Utilisation

```bash
cd terraform
export HCLOUD_TOKEN=$(security find-generic-password -a "$USER" -s hcloud-token -w)
terraform init
terraform plan      # toujours relire avant d'appliquer
terraform apply
```

Le jeton n'est jamais écrit dans un fichier : le provider lit la variable `HCLOUD_TOKEN`.

## Règles

- Toujours lire le `plan` avant `apply`. Une ligne `# forces replacement` ou `destroy` sur le serveur → **on n'applique pas**.
- Le fichier `terraform.tfstate` **ne doit jamais être commité** (ignoré par `.gitignore`).
- Le fichier `.terraform.lock.hcl` **doit être commité** : il fige la version du provider.

## Limite connue

Le state est **local** (sur le poste qui lance Terraform). S'il est perdu, il faut réimporter les ressources.
Un backend distant sera mis en place dans un prochain ticket.