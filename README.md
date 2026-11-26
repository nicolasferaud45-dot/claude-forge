# claude-forge — équipe d'agents Claude Code pour le dev logiciel

`/forge <ta demande>` → scout → analyse → brainstorm/critique → build ⇄ tests → revues parallèles ⇄ corrections → juge final → leçons.

## Install
    ./install.sh            # global (~/.claude)
    ./install.sh ~/monprojet  # un seul projet
    ./install.sh --po ~/neos-srt-connect   # + kit product owner (stories NEOS)
    ./install.sh --neos ~/neos-server      # dev NEOS : /forge lit les stories et applique le playbook UX

## Kit product owner (`--po`)

Pour écrire des stories NEOS avec Claude, en gardant un historique repris d'une session à l'autre.

| Élément | Rôle |
|---|---|
| skill `neos-story` | Story **courte** en anglais (≤ 120 lignes) : essentiels d'abord (Context, User story, UI details, AC sur une ligne, Open questions), puis section dev qui commence par le risque principal. L'investigation va dans `analysis.md`. Claude te prévient quand une story est à splitter (trop longue, 10 AC ou plus, AC livrables séparément, plusieurs écrans). Exemples dans `examples/`. |
| `/nouvelle-story <titre ou clé Jira>` | Crée `stories/<KEY>-<slug>/story.md` + `notes.md` et propose la branche `story/<KEY>-…` |
| `/reprendre <KEY>` | Recharge la story, ses notes et ses dépendances (`Depends on`) |
| `/fin-story` | Clôture : Definition of Ready, décisions, commit, fusion dans `main` |
| `/nouvel-epic <titre>` | Epic technique : première passe d'impact sur le code, AC de résultat, tes **pistes non contraignantes** (niveau data model / architecture), questions pour le dev. Le dev tranche et fait son découpage en stories. |
| `/question-dev <KEY> <question>` | Consigne une question du dev dans `questions.md` et prépare ta réponse (à valider) |
| `/technical-story <titre ou clé>` | Story technique **légère**, écrite vite (≈ 40 lignes) : besoin chiffré, exigences testables, AC de résultat, hors périmètre. Pas de recherche de code ni d'analyse : le développeur fait l'analyse, la conception et le code (par exemple avec `/forge`). |
| `/verifier-livraison <KEY> <branche>` | Après le développement : vérifie le code livré contre chaque AC (code + test qui le prouve), et produit un **plan de recette proportionné au risque** dans `verification.md` : AC à tester, non-régression par parcours, ce qu'on peut sauter, avec un **indice de confiance** (élevé / moyen / faible) et ses raisons. Le risque vient d'un script déterministe (`change_risk.py`, gratuit en tokens) : taille du changement, nombre d'appelants, corrections passées, migrations, sécurité, interfaces, tests ajoutés, couverture JaCoCo des lignes modifiées si un rapport existe déjà. Réutilise le `verdict.md` de `/forge` quand le dev le joint. |
| `/nouveau-bug <description>` | Ticket de bug : scénario (avec environnement et données de test), résultat actuel / attendu, impact, depuis quand, causes probables avec preuve et confiance, pistes non contraignantes, test cases |
| `/revue-ux [KEY]` | Revue UX de la story et de la maquette contre le playbook NEOS, avant Ready |
| `CLAUDE.md` (projet) | Règles de travail : Claude détecte une fin de story ou un changement de sujet et **propose** l'action (jamais de commit/push sans accord) |

Passage au dev : le dev reçoit dans Jira la partie 1 de la story, `story.md` et `analysis.md`. L'**Impact map** en tête d'`analysis.md` (fichier:lignes, changement, AC, confiance) est le point de départ de son agent : `/forge story.md` vérifie ce qui a bougé depuis `Code read at` et n'explore que les trous. Le juge note le code contre les AC du PO. Le code applicatif est en **lecture seule** côté PO (`source/`).

Ton expertise compte : Claude vérifie quand tu le contredis, te propose des **requêtes SQL en lecture seule** à lancer pour valider ses hypothèses (il n'a pas accès à la base), et consigne tes résultats. Tes pistes de solution sont bienvenues jusqu'au niveau data model / architecture, marquées « non-binding » : le dev décide.

**Ce kit fixe des réglages par défaut, pas un carcan** : une demande explicite de ta part passe toujours avant (une requête telle que tu la veux, un script, une story plus longue…). Seule limite dure : `source/` en lecture seule, ton choix, que Claude t'explique comment lever si tu le demandes.

Règles d'or : **les fichiers sont la mémoire, pas la conversation** · une session = une story · `main` = référentiel validé, une branche par story, fusionnée à la fin.

**Économie de tokens** (chaque message renvoie toute la conversation) : au plus 3 recherches `neos-code-scout` par message (4 pour un epic), annoncées ; lecture par plages de lignes, modifications ciblées plutôt que réécriture ; captures de maquette une seule fois, à la fin. Un hook (`session-guard.sh`) prévient quand la conversation dépasse ~100k tokens : Claude propose alors `notes.md` + commit + `/clear` + `/reprendre <KEY>`. Seuil réglable avec `FORGE_SESSION_GUARD_TOKENS` (`0` = désactivé). Un gros lot de documents (dossier, archive) est d'abord inventorié, puis trié par l'agent `neos-doc-scout`, qui renvoie une ligne par document. `INDEX.md`, régénéré par un hook à chaque début de session et à chaque sauvegarde (non versionné), liste stories, bugs et epics avec statut et prochaine étape : Claude le lit au lieu d'ouvrir chaque story.

**Questions numérotées sans ambiguïté** : les questions qui t'attendent sont **Q1**, **Q2**… en fin de message, et gardent leur numéro pendant toute la story (chat, `story.md`, `notes.md`). Les options à choisir sont A, B, C ; les étapes 1, 2, 3 ; le reste en puces. Réponds `Q2 : …`.

Playbooks : `.claude/skills/neos-story/references/` (version agent) et `docs/playbooks/neos-product-ux-playbook.html` (version complète, à ouvrir dans un navigateur).

## Mesures (kit PO)

Les mesures **informent, elles ne bloquent jamais**.
- **Automatiques** (longueur, AC, Impact map, chemins valides au commit lu, fraîcheur, hypothèses contre-vérifiées, corrections, questions du dev) : recalculées par un hook à chaque sauvegarde de `story.md` ou `analysis.md`, dans `metrics.csv`. Claude ne signale que ce qui dérape.
- **Juge indépendant** (`/mesure-story`, lancé aussi à Ready par `/fin-story`) : testabilité, compréhension, couverture, cohérence, UX, notées de 1 à 5 par un agent qui n'a pas vu la conversation.
- **Résultats réels** (`/resultat-story`) : AC validés du premier coup par forge, impacts manqués, bugs de recette dus à un AC manquant.
- **Bilan mensuel** (`/bilan-mesures`) : les notes prédisent-elles les résultats ? Où Claude se trompe-t-il ?

Script : `.claude/skills/neos-story/scripts/story_metrics.py <dossier> [--csv metrics.csv]`. `install.sh --po` ajoute les hooks (mesures, session-guard) et les règles `source/` à un `settings.json` existant sans rien retirer.

## Agents et modèles
| Agent | Rôle | Modèle | Pourquoi |
|---|---|---|---|
| forge-scout | carto du code, commandes, triage S/M/L | Haiku 5.5 | rapide, ~40x moins cher qu'Opus |
| forge-analyst | exigences, critères d'acceptation (AC) | Opus 5.5 | précision |
| forge-architect | 2-3 options, décision, plan | Fable 5.2 | raisonnement le plus profond, appelé 1-3 fois |
| forge-critic | attaque le plan avant le code | Opus 5.5 | regard indépendant d'un autre modèle |
| forge-builder | implémente, corrige | Opus 5.5 | meilleur rapport qualité/coût en code |
| forge-tester | tests écrits depuis les AC, pas depuis le code | Sonnet 5.5 | volume, indépendance |
| forge-reviewer | correction, design, perf | Opus 5.5 | |
| forge-security | OWASP/CWE, secrets, deps | Opus 5.5 | |
| forge-ux | UX, a11y WCAG, DX CLI/API — applique le playbook UX du projet (NEOS) en priorité, sinon frontend-design | Sonnet 5.5 | |
| neos-doc-scout | tri en lecture seule d'un lot de documents (dossier, archive, export de fichiers `.md`) : une ligne par document (titre, résumé, pertinence) | Sonnet 5.5 (medium) | contexte séparé : un gros dossier ne remplit plus la session du PO ; trier n'exige pas Opus |
| neos-code-scout | recherche de code en lecture seule pour l'analyse d'impact du PO (renvoie des lignes d'Impact map) | Opus 5.5 (medium story, high epic) | contexte séparé : la session du PO garde les conclusions, pas les fichiers ; Opus pour ne rater aucun impact indirect |
| forge-judge | vérifie chaque AC, note, ship/rework, écrit les leçons, et un **plan de recette** (AC → test qui le prouve, non-régression par risque, confiance) à joindre au ticket | Fable 5.2 | dernier verrou, appelé 1-2 fois |
| neos-delivery-check | côté PO : vérifie une livraison contre les AC et transforme le risque calculé en plan de recette | Opus 5.5 (high) | indépendant du dev ; une erreur ici coûte un bug en production |

## Boucles de rétroaction (toutes plafonnées)
1. Design : architect ⇄ critic (≤ 2 tours) + validation humaine du plan
2. Build ⇄ tests (≤ 3)
3. Revues parallèles ⇄ corrections (≤ 3) — seuls les reviewers en échec sont relancés
4. Juge → rework (≤ 1)
5. Apprentissage : le juge écrit `.forge/lessons.md`, lu par le scout au run suivant

Plafond atteint ou aucun progrès entre deux tours → escalade vers toi, pas de boucle infinie.

## Options
`--auto` (pas de validation du plan) · `--size S|M|L` · `--no-ux` · `--no-security` · `--no-fable`

## Fable indisponible → Opus 5.5
- **Automatique** : si un appel Fable échoue (modèle absent du plan, quota, rate limit), l'orchestrateur relance le même appel sur Opus 5.5 en effort `xhigh`, le note dans `$RUN/models.txt`, ne réessaie plus Fable pendant le run, et le signale dans le rapport.
- **Forcé** : `/forge --no-fable …` pour un run, ou `./install.sh --no-fable [projet]` pour installer architecte et juge directement sur Opus.
- **Session principale** : lance `/forge` depuis une session Opus (`/model opus`). L'orchestrateur ne fait que router ; Fable reste réservé à l'architecte et au juge.

## Artefacts
`.forge/runs/<id>/` : prompt, scout, brief, plan, critiques, build-log, findings-*.json, verdict.

## Économie de tokens et cache
- **Context pack** : `scout.md` liste fichiers + plages de lignes ; chaque agent le lit d'abord et ne ré-explore pas le repo.
- **Cache de prompt** : les définitions d'agents sont des préfixes fixes (mis en cache) ; prompts construits avec un gabarit stable, partie variable à la fin. Ne pas modifier les agents pendant un run.
- **Re-revues en delta** : snapshots `git write-tree` (index temporaire, aucun commit) → `delta-<n>.patch` au lieu du diff complet.
- **Sorties silencieuses** : tests/builds redirigés dans `$RUN/logs/`, lecture de `tail`/`grep` seulement.
- **Orchestrateur léger** : il lit les verdicts (`jq`, `head`), pas les rapports.
- **Taille S** : pas d'architecte (Fable) — le plan tient dans le brief.
- **Effort** : tester et ux en `medium` (ux en `high` sur les tâches L), voir le tableau de routage.
- **Tests sans agent quand ils passent** : le testeur écrit les tests en parallèle du builder sans les lancer ; l'orchestrateur lance la suite lui-même et n'appelle le testeur (mode triage) qu'en cas d'échec. Fichiers de tests d'acceptation réservés au testeur → pas de conflit d'édition.
- **Juge** : réutilise les logs de checks si l'arbre git n'a pas changé (même tree id), et se concentre sur les critères d'acceptation.
- **Leçons** : `.forge/lessons.md` plafonné à 25 lignes.
- **Token guard** : install projet → `.claude/settings.json` interdit la lecture de `node_modules/`, `dist/`, lockfiles, `.env` (seulement si le fichier n'existe pas).

## Modèle et effort selon la taille
L'orchestrateur fixe modèle et effort à chaque appel (tableau dans `.claude/skills/forge/SKILL.md`) : qualité maximale là où elle paie (builder et critique en `xhigh` sur M/L, Fable pour l'architecte et le juge sur M/L), économie sur le mécanique et les petites tâches (scout Haiku, reviewer Sonnet et juge Opus sur S, analyste Sonnet quand une story fournit déjà les AC).

## Réglage coût
Moins cher : `--no-fable` (architecte et juge sur Opus). Plus de qualité : passer le reviewer et la sécurité en `max` dans le tableau de routage (rendement décroissant selon la doc).
