# Lire le résultat

Le rapport commence par ce qui fonctionne maintenant, puis le score, le tableau des AC, les boucles utilisées, les modèles réellement employés et les risques restants.

## Le verdict du juge

Le juge n'a rien vu des discussions : il note les artefacts et le code. Il vérifie chaque AC lui-même, regarde les findings bloquants ouverts et note six dimensions sur 5.

`ship` exige tous les AC remplis, les contrôles verts, aucun finding blocker ou major ouvert et aucune note sous 3. Il réutilise les logs de contrôle si l'arbre git n'a pas bougé.

## Les revues

Code, sécurité et UX rendent un JSON : dimension, verdict, findings. Chaque finding cite `fichier:ligne` et un scénario d'échec ou d'attaque concret, sinon il n'existe pas.

Seules les revues en échec sont relancées, sur le delta depuis la revue précédente. Les findings minor et nit ne bloquent jamais.

## Ce que forge ne fait pas

Il ne commit ni ne push, sauf demande. Avant de déclarer vert, l'orchestrateur lit la vraie sortie de la commande de test, pas l'affirmation d'un agent.

## Où regarder

Tout est dans `.forge/runs/<date>-<slug>/` (ignoré par git) : `brief.md`, `plan.md`, les critiques, `build-log.md`, `findings-*.json`, `verdict.md`, `models.txt`, les patchs.

`models.txt` dit si le repli Fable → Opus a eu lieu. `.forge/lessons.md`, commité et limité à 25 lignes, garde les leçons du juge ; le scout du run suivant les lit.
