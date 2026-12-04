# ADR 0002 — HTTPS avec sslip.io et Let's Encrypt, sans nom de domaine

- **Statut** : accepté
- **Date** : 2026-12-04

## Contexte

L'API doit être exposée en **HTTPS** : elle transporte des mots de passe et des jetons JWT.

Un certificat Let's Encrypt exige un **nom de domaine**, pas une simple adresse IP. Or le projet n'a pas encore de nom de domaine.

## Décision

L'API est exposée via **sslip.io**, un service DNS gratuit qui transforme un nom contenant une IP en cette même IP :

`rdv-api.167-233-196-167.sslip.io` → `167.233.196.167`

Dans le cluster :

- **Traefik** (le contrôleur Ingress livré avec k3s) reçoit le trafic sur les ports 80 et 443 ;
- **cert-manager** obtient et renouvelle automatiquement un certificat **Let's Encrypt**, par le challenge HTTP-01.

## Alternatives écartées

| Alternative | Raison du rejet |
|---|---|
| Acheter un nom de domaine | possible plus tard ; pas indispensable pour démarrer |
| Certificat auto-signé | les navigateurs et les clients l'affichent comme non sûr |
| HTTP simple | inacceptable pour des mots de passe et des jetons |
| Caddy devant le cluster | doublon avec Traefik, et hors de Kubernetes |

## Conséquences

- ✅ Un vrai HTTPS reconnu partout, gratuit et renouvelé automatiquement.
- ✅ Passer à un vrai domaine plus tard ne demandera que de changer le nom d'hôte dans l'Ingress.
- ⚠️ Dépendance à un service tiers (sslip.io) : s'il tombe, le nom ne résout plus.
- ⚠️ Let's Encrypt limite le nombre de certificats délivrés. Les essais se feront d'abord avec l'émetteur **staging** de Let's Encrypt, puis avec l'émetteur de production une fois que tout fonctionne.