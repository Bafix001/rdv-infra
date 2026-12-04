# Ansible — configuration des serveurs

Ce dossier configure le **système** des serveurs créés par Terraform.

| Fichier | Rôle |
|---|---|
| `ansible.cfg` | configuration d'Ansible : inventaire par défaut, Python à utiliser sur les serveurs |
| `inventaire.yml` | liste des serveurs et paramètres de connexion (groupe `prod`) |
| `durcissement.yml` | playbook de durcissement du serveur de production |

## Ce que fait `durcissement.yml`

1. **Paquets de base** : liste des paquets à jour ; `fail2ban` et `unattended-upgrades` installés, fail2ban actif.
2. **Retrait de Docker** : paquets, données (`/var/lib/docker`, `/var/lib/containerd`), dépôt apt, clé et groupe. k3s embarque son propre moteur de conteneurs.
3. **Durcissement SSH** : fichier `/etc/ssh/sshd_config.d/00-durcissement.conf`
   - connexion `root` interdite ;
   - connexion par mot de passe interdite, uniquement par clé.

   Le fichier est validé par `sshd -t` **avant** d'être mis en place, et SSH est **rechargé** (sans couper les sessions) seulement s'il a changé.

## Utilisation

Depuis le dossier `ansible/` :

```bash
ansible prod -m ping                                  # test de connexion
ansible-playbook durcissement.yml -K --check --diff   # simulation : toujours en premier
ansible-playbook durcissement.yml -K                  # application
```

`-K` demande le mot de passe `sudo` de l'utilisateur `deploy`. Il n'est stocké nulle part.

## Règles

- Toujours lancer en **simulation** (`--check --diff`) avant d'appliquer.
- Garder une **session SSH ouverte** pendant toute modification de la config SSH.
- Un playbook doit être **idempotent** : un second lancement doit afficher `changed=0`.
- La clé **privée** SSH n'est jamais dans le dépôt : l'inventaire ne contient que son chemin.