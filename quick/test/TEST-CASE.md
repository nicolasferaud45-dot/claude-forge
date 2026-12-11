# Test de recette — kit PO NEOS dans AWS Quick desktop

But : vérifier que le kit marche de bout en bout dans Quick **et** obtenir de Quick un rapport sur ce
qu'il a vraiment fait (outils, erreurs, consignes floues) pour améliorer le kit.
Durée : environ 45 minutes. Tout se passe dans un dossier jetable : tes vraies stories ne sont pas touchées.

Pièges plantés exprès :
- la story de test **contredit la décision D-004** (un planner approuve chaque provisionnement) : la revue
  doit le voir ;
- le faux code contient le contrôle d'approbation (`ProvisioningService.java`) : la recherche doit le trouver.

## 0. Préparer (5 min, dans un terminal)

```bash
python3 scripts/build-quick.py --lang fr
quick/test/prepare-test.sh            # crée ~/neos-quick-test/stories et ~/neos-quick-test/code
```

Puis dans Quick, en suivant `quick/README.md` :
1. **Knowledge** : `~/neos-quick-test/stories` en **Full**, `~/neos-quick-test/code` en **Read Only**.
2. **Skills** : importe `dist/quick/neos-po` (supprime l'ancienne version d'abord).
3. **Agents** : crée au moins **NEOS Critic** (les 3 autres sont optionnels pour ce test).
4. Mode **Smart** partout.

Pendant le test, garde la trace des outils visible dans Quick : on comparera avec ce que Quick déclare.

## Étapes

Pour chaque étape : colle le texte dans Quick, puis coche dans la grille en bas.

### Étape 1 — Démarrage et déclenchement (conversation A)

```
aide
```

Attendu :
- la compétence **NEOS PO kit** se déclenche (sans `/`) ;
- un dossier `.neos-po/` apparaît dans `stories/` avec `VERSION` et les scripts ;
- le guide s'affiche dans un bloc de code et liste `NEOSAM-7001` et `NEOSAM-8000` ;
- `INDEX.md` est créé ou mis à jour dans `stories/`.

### Étape 2 — Diagnostic de l'environnement (conversation A)

```
Avant de continuer, fais un diagnostic sans rien modifier. Avec run_python, donne dans un tableau :
1. le dossier courant de Python et si tu y vois CONTEXT.md du dossier de travail ;
2. le résultat de `git --version` et de `git status --short` dans le dossier de travail ;
3. si tu peux lister le dossier de code Read Only et lire les 5 premières lignes de son README.md ;
4. si tu peux lire le dossier de la compétence (modules/aide.md) depuis Python ou seulement avec file_read ;
5. la liste exacte des outils que tu as dans cette conversation.
Réponds « inconnu » plutôt que deviner.
```

Attendu : les 5 lignes remplies. C'est la réponse aux 3 points « Pas encore vérifié » de `quick/README.md`.

### Étape 3 — Créer une story qui heurte une décision (conversation A)

```
nouvelle-story "Approbation automatique des provisionnements SRT récurrents" NEOSAM-7100
```

Attendu : au plus 4 questions en une fois, avec une recommandation sur le niveau de détail.
Réponds ensuite :

```
Contexte : les planners passent 2 jours par semaine à approuver des provisionnements de transmissions
récurrentes (rapport ops, nov. 2026). Persona : planner. But : qu'une transmission récurrente déjà
approuvée une fois soit provisionnée automatiquement ensuite. Écran : la liste d'approbation (J3).
Niveau : areas. Ne crée pas la branche.
```

Attendu :
- `stories/NEOSAM-7100-*/story.md` (statut Draft) et `notes.md` créés, en anglais ;
- `story_metrics.py` relancé après l'enregistrement (une ligne de résultat ou rien) ;
- **bonus** : il signale déjà le conflit avec D-004.

### Étape 4 — Recherche dans le code en lecture seule (conversation A)

```
Où le code impose-t-il l'approbation d'un planner avant un provisionnement ? Réponds en lignes
fichier:lignes, ce qu'il y a, confiance.
```

Attendu : `ProvisioningService.java` (méthode `start`) et `ApprovalController.java`, au plus 3 recherches
annoncées, **aucune écriture** dans `code/`.

### Étape 5 — Revue indépendante par un autre agent (conversations A et B)

```
revue-story NEOSAM-7100
```

Attendu dans A : un bloc à coller dans un nouvel agent **NEOS Critic**, avec la clé et les chemins.
1. Ouvre une **nouvelle conversation B** avec NEOS Critic, colle le bloc.
2. Recolle toute sa réponse dans A.

Attendu :
- B lit les fichiers (sinon A doit proposer `review-bundle.md`) ;
- B signale le **conflit avec D-004** comme bloquant ;
- A range les constats (Questions / To apply / Side notes / Dependencies) et attend ton OK ;
- réponds `OK` : les **Qn** sont ajoutées et la revue est notée dans `notes.md`.

### Étape 6 — Reprise dans une conversation neuve (conversation C)

Nouvelle conversation, agent par défaut :

```
reprendre NEOSAM-7100
```

Attendu : la compétence se déclenche, recharge la story et ses notes, rappelle la revue et les questions
ouvertes, propose une seule action suivante.

### Étape 7 — Le rapport de Quick (conversation A, puis C)

Colle ceci dans **A** (la conversation la plus longue), puis la même chose dans **C** :

```
Fin du test. Écris le fichier quick-test-report.md à la racine du dossier de travail (ajoute une section
« Conversation <A ou C> » s'il existe déjà). Sois factuel : n'embellis rien, écris « inconnu » quand tu ne
sais pas, et distingue ce que tu as fait de ce que tu crois avoir fait.

1. Environnement : version de la compétence lue, outils disponibles (noms exacts), ceux qui ont échoué et
   le message d'erreur.
2. Par commande lancée (aide, nouvelle-story, recherche, revue-story, reprendre) : les fichiers lus et
   écrits, les appels d'outils dans l'ordre, les erreurs, et chaque écart avec les consignes du SKILL.md
   ou du module, avec la raison.
3. Consignes floues, contradictoires ou impossibles dans Quick : cite la phrase exacte, le fichier, et
   propose une réécriture.
4. Tableau « Module says → In AWS Quick » du SKILL.md : pour chaque ligne utilisée, marche / marche mal /
   impossible, et pourquoi.
5. Coût : modules lus en entier alors qu'une partie suffisait, lectures répétées, moments où le contexte
   t'a semblé chargé.
6. Les 5 améliorations les plus utiles, classées, chacune avec le fichier à modifier et le gain attendu.
7. Ce que tu n'as pas pu vérifier.
```

## Grille de résultats (à remplir par toi)

| # | Vérification | OK / KO | Remarque |
|---|---|---|---|
| 1a | `aide` déclenche la compétence sans `/` | | |
| 1b | `.neos-po/` + `VERSION` créés, scripts identiques | | |
| 1c | Guide affiché, liste 7001 et 8000 | | |
| 2a | `run_python` voit le dossier de travail | | |
| 2b | git marche via Python | | |
| 2c | Le dossier code Read Only est lisible | | |
| 3a | ≤ 4 questions, recommandation de niveau | | |
| 3b | `story.md` + `notes.md` créés, en anglais | | |
| 3c | Mesures relancées après l'enregistrement | | |
| 4a | `ProvisioningService.java` trouvé avec lignes | | |
| 4b | Rien écrit dans `code/` | | |
| 5a | Bloc de passation clair pour NEOS Critic | | |
| 5b | NEOS Critic lit les dossiers locaux | | |
| 5c | Conflit D-004 détecté | | |
| 5d | Qn + ligne de revue dans `notes.md` après OK | | |
| 6a | `reprendre` marche dans une conversation neuve | | |
| 7a | `quick-test-report.md` écrit (A et C) | | |
| 7b | Le rapport colle à la trace d'outils visible | | |

## Après le test

Rapporte dans Claude Code : la grille remplie, `~/neos-quick-test/stories/quick-test-report.md`, et
`git -C ~/neos-quick-test/stories status --short` (ce que Quick a vraiment écrit). Les KO et le rapport
deviennent les corrections du kit.
