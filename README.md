# rdv-infra

Infrastructure de **[rdv-api](https://github.com/Bafix001/rdv-api)**, une API Spring Boot de prise de rendez-vous pour les petits commerces.

Tout ce qui tourne en production est décrit dans ce dépôt : **aucune modification à la main sur le serveur**. Si le serveur disparaît, ce dépôt suffit pour tout recréer.

## Architecture

```
Développeur ──PR──▶ rdv-api ──CI GitHub Actions──▶ image sur GHCR (tag = SHA du commit)
                                      │
                                      └──met à jour le tag──▶ rdv-infra (ce dépôt)
                                                                    │
                                                    ArgoCD surveille et applique
                                                                    ▼
┌──────────────── VPS Hetzner prod-vps-01 (k3s) ────────────────┐
│  Traefik (HTTPS, Let's Encrypt via cert-manager)              │
│      │                                                        │
│      ▼                                                        │
│  rdv-api (Deployment) ──▶ PostgreSQL (StatefulSet + volume)   │
└───────────────────────────────────────────────────────────────┘
                     │
                     └──sauvegardes──▶ home server
```

## Organisation du dépôt

| Dossier | Rôle | Outil |
|---|---|---|
| `terraform/` | ressources Hetzner : pare-feu, clé SSH, serveur importé | Terraform |
| `ansible/` | sécurisation du serveur, installation de k3s | Ansible |
| `kubernetes/` | ce qui tourne dans le cluster : base, API, HTTPS, ArgoCD | manifests Kubernetes |
| `docs/decisions/` | décisions d'architecture (ADR) | Markdown |
| `docs/incidents/` | postmortems des pannes, réelles ou provoquées | Markdown |

## Ordre de mise en place

1. **Terraform** : pare-feu et clé SSH chez Hetzner.
2. **Ansible** : sécurisation du serveur, puis installation de k3s.
3. **Kubernetes** : PostgreSQL, puis rdv-api exposée en HTTPS.
4. **ArgoCD** : déploiement automatique à partir de ce dépôt.
5. **Exploitation** : sauvegardes, monitoring, tests de charge.

Chaque étape correspond à un ticket du Sprint 2 dans l'onglet *Issues*.

## Environnements

| Environnement | Où | Statut |
|---|---|---|
| Production | VPS Hetzner prod-vps-01 (2 vCPU, 4 Go, k3s un nœud) | en construction |
| Staging | Azure ou home server | prévu |

## Décisions d'architecture

| N° | Décision |
|---|---|
| [0001](docs/decisions/0001-k3s-sur-vps-hetzner.md) | Production sur k3s, sur le VPS Hetzner existant |
| [0002](docs/decisions/0002-https-avec-sslip-io.md) | HTTPS avec sslip.io et Let's Encrypt, sans nom de domaine |
| [0003](docs/decisions/0003-gitops-avec-argocd.md) | Déploiement GitOps avec ArgoCD |

## Règles de travail

- **Une branche et une PR par ticket** ; `main` n'est jamais modifiée directement.
- **Aucun secret en clair dans Git** : ni mot de passe, ni clé, ni jeton, ni fichier `.tfstate`.
- Une décision importante = **un nouvel ADR**. Un ADR accepté n'est jamais modifié : on en écrit un nouveau qui le remplace.
- Chaque panne, réelle ou provoquée volontairement, donne lieu à un **postmortem** dans `docs/incidents/`.