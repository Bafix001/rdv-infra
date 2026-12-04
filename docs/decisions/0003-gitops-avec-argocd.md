# ADR 0003 — Déploiement GitOps avec ArgoCD

- **Statut** : accepté
- **Date** : 2026-12-04

## Contexte

Une fois l'application installée dans le cluster, chaque nouvelle version doit arriver en production :

- sans commande manuelle sur le serveur ;
- avec une trace de qui a changé quoi, et quand ;
- avec la possibilité de revenir en arrière facilement.

## Décision

On applique le principe **GitOps** : le dépôt `rdv-infra` est la **seule source de vérité** de ce qui tourne dans le cluster.

- **ArgoCD**, installé dans le cluster, surveille le dossier `kubernetes/` de ce dépôt et applique automatiquement chaque changement.
- La CI de `rdv-api` construit l'image, la publie sur GHCR avec le tag du commit (SHA), puis **met à jour ce tag dans `rdv-infra`**.
- Revenir en arrière = annuler (revert) le commit dans `rdv-infra`.

## Alternatives écartées

| Alternative | Raison du rejet |
|---|---|
| La CI lance `kubectl apply` (mode « push ») | la CI aurait besoin d'un accès administrateur au cluster ; l'état réel peut s'écarter de Git sans que personne le voie |
| Flux | très bon outil aussi ; ArgoCD est plus répandu dans les offres d'emploi et a une interface web |
| Tag `latest` | on ne sait plus quelle version tourne, et revenir en arrière est impossible |

## Conséquences

- ✅ Historique complet des déploiements dans Git ; retour en arrière en un revert.
- ✅ Le cluster va chercher les changements lui-même (mode « pull ») : aucun accès au cluster depuis l'extérieur.
- ✅ ArgoCD corrige les modifications faites à la main dans le cluster.
- ⚠️ ArgoCD consomme de la mémoire (quelques centaines de Mo) sur un serveur de 4 Go.
- ⚠️ Les **secrets** (mot de passe de la base, clé JWT) ne peuvent pas être mis en clair dans Git : ils seront d'abord créés à la main, puis gérés par une solution dédiée (par exemple Sealed Secrets) dans un ticket ultérieur.