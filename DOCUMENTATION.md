# app-fixes

Mes correctifs d'applis, à publier sur GitHub. Créé le 2026-12-23.

## Fichiers
| Fichier | Contient |
|---|---|
| `README.md` | Page d'accueil : liste des correctifs, comment participer |
| `LICENSE` | Licence MIT : tout le monde peut réutiliser et modifier |
| `steelseries-gg-moments/fix.ps1` | Applique, retire ou vérifie le correctif SteelSeries |
| `steelseries-gg-moments/README.md` | Bug, cause, mode d'emploi |
| `DOCUMENTATION.md` | Ce fichier |

## Lancer
`powershell -ExecutionPolicy Bypass -File .\steelseries-gg-moments\fix.ps1 -Status`

## Revenir en arrière
Même commande avec `-Restore` à la place de `-Status`.

## Ajouter un correctif
Un dossier par appli : le script, un retour en arrière, un README. Puis une ligne dans le tableau de `README.md`.

## Pièges
- Ne jamais y mettre les fichiers d'une appli (`app.asar`, `.exe`, `.dll`) : ils appartiennent à l'éditeur.
- Avant de publier : pas d'adresse mail personnelle dans les commits.
- `fix.ps1` est la version anglaise de `corriger.ps1` (dossier `apps\correctif-steelseries-moments`) : reporter les changements dans les deux.