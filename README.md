# claude-forge — équipe d'agents Claude Code pour le dev logiciel

`/forge <ta demande>` → scout → analyse → brainstorm/critique → build ⇄ tests → revues parallèles ⇄ corrections → juge final → leçons.

## Install
    ./install.sh            # global (~/.claude)
    ./install.sh ~/monprojet  # un seul projet
    ./install.sh --po ~/neos-srt-connect   # + kit product owner (stories NEOS), commandes en français
    ./install.sh --po --lang en ~/projet   # commandes en anglais (--lang es : en espagnol)
    ./install.sh --neos ~/neos-server      # dev NEOS : /forge lit les stories et applique le playbook UX

## Kit product owner (`--po`)

Pour écrire des stories NEOS avec Claude, en gardant un historique repris d'une session à l'autre.

| Élément | Rôle |
|---|---|
| skill `neos-story` | Story **courte** en anglais (≤ 120 lignes) : essentiels d'abord (Context, User story, UI details, AC sur une ligne, Open questions), puis section dev qui commence par le risque principal. L'investigation va dans `analysis.md`. Claude te prévient quand une story est à splitter (trop longue, 10 AC ou plus, AC livrables séparément, plusieurs écrans). Exemples dans `examples/`. |
| `CLAUDE.md` (projet) | Règles de travail : Claude détecte une fin de story ou un changement de sujet et **propose** l'action (jamais de commit/push sans accord) |

### Commandes, en une seule langue

`--lang fr|en|es` choisit la langue des commandes (défaut : celle de l'installation précédente, sinon demandée dans un terminal, sinon `fr`). **Seule cette langue est installée** : le menu `/` reste court, et chaque mention d'une commande dans le kit (CLAUDE.md, skills, hooks) est réécrite dans cette langue. Réinstaller avec une autre langue retire les commandes de l'ancienne. Les noms sont dans `.claude/i18n/commands.tsv` ; les instructions pour Claude restent en anglais, et Claude te répond dans ta langue.

| Étape | fr | en | es | Rôle |
|---|---|---|---|---|
| Commencer | `/nouvelle-story` | `/new-story` | `/nueva-historia` | Crée `stories/<KEY>-<slug>/story.md` + `notes.md` et propose la branche `story/<KEY>-…`. Te demande le **niveau de détail** : `frame` (besoin et AC, le dev fait toute l'analyse), `areas` (zones touchées et risque principal, sans `fichier:ligne`) ou `detailed` (Impact map `fichier:ligne` dans `analysis.md`) ; modifiable à tout moment, comparé aux résultats par `/bilan-mesures`. Ajoute `technique` (ou un titre clairement technique) pour une story technique **légère** (≈ 40 lignes) : besoin chiffré, exigences testables, AC de résultat, pas de recherche de code, le dev fait l'analyse et la solution |
| | `/nouveau-bug` | `/new-bug` | `/nuevo-bug` | Ticket de bug : scénario, actuel / attendu, impact, depuis quand, causes probables avec preuve et confiance, pistes non contraignantes |
| | `/nouvel-epic` | `/new-epic` | `/nueva-epica` | Epic (produit ou technique) pour **un projet complet** (plusieurs livraisons, zones ou dépôts, migration), **cadré en PM** : problème, direction, priorité, budget de temps (*appetite*), contraintes, périmètre avec **no-go**, **impacts sur le périmètre** (décisions, tickets en cours, parcours du playbook, contrats, zones touchées), AC de résultat, **ce qu'il faut tester** à haut niveau (pour la Definition of Done : parcours à prouver, non-régression, où), tes **pistes non contraignantes**, questions pour le dev. Pas de `fichier:ligne` : l'analyse détaillée est au développeur. Passe d'impact profonde sur le code seulement si tu la demandes |
| Reprendre | `/reprendre` | `/resume-story` | `/retomar` | Recharge la story, ses notes et ses dépendances (`Depends on`) |
| | `/aide` | `/guide` | `/ayuda` | Tes stories en cours (avec la commande exacte pour reprendre chacune) et toutes les commandes par étape |
| Pendant l'écriture | `/revue-story` | `/story-review` | `/revision-historia` | **Avocat du diable** avant Ready, par un agent indépendant (`neos-story-critic`, Opus, lecture seule) qui n'a pas vu la conversation : contradictions avec le scope NEOS (`CONTEXT.md`), les personas, les décisions validées et les autres stories (Done compris), AC contradictoires entre eux, coût caché, ergonomie contre le playbook UX pour une story `ui-change`. Au plus 10 constats sourcés ; chaque question devient un **Qn** |
| | `/question-dev` | `/dev-question` | `/pregunta-dev` | Consigne une question du dev dans `questions.md` et prépare ta réponse (à valider) |
| | `/mesure-story` | `/measure-story` | `/medir-historia` | Mesures automatiques + notes d'un juge indépendant |
| | `/fin-story` | `/end-story` | `/cerrar-historia` | Clôture : Definition of Ready, décisions, commit, fusion dans `main` |
| Plan du dev (epic) | `/verifier-proposition` | `/check-proposal` | `/verificar-propuesta` | Compare la proposition du développeur à ton cadrage, par un agent indépendant (`neos-proposal-check`, Opus, lecture seule) : AC couverts, no-go et contraintes respectés, **ratio estimation / budget de temps**, pistes adoptées ou rejetées (avec raison), **ce que ton cadrage a raté**, décisions qu'il te demande. Recommande **Go, Rework, Hold ou Stop** ; tu décides, la décision est consignée dans `proposal-review.md` |
| Après livraison | `/verifier-livraison` | `/check-delivery` | `/verificar-entrega` | Vérifie le code livré contre chaque AC et produit un **plan de recette proportionné au risque** dans `verification.md`, avec un **indice de confiance**. Le risque vient d'un script déterministe (`change_risk.py`, gratuit en tokens). Réutilise le `verdict.md` de `/forge` quand le dev le joint |
| | `/resultat-story` | `/story-outcome` | `/resultado-historia` | Résultats réels : AC validés du premier coup, impacts manqués, bugs de recette |
| Chaque mois | `/bilan-mesures` | `/metrics-review` | `/balance-metricas` | Les notes du juge prédisent-elles les résultats ? |

**Story technique ou epic ?** Règle identique dans les deux skills : un livrable dans une seule zone, ≤ ~8 AC → story technique ; plusieurs livraisons, zones ou dépôts, ou une migration → epic. Claude propose une fois de basculer si le sujet grossit (ou si l'epic ne touche qu'une zone) ; tu décides.

**Pense-bêtes** : une story, un bug ou un epic repéré en cours de route est noté en une ligne dans `notes.md` (`## Future consideration`, `- [ ] titre (story|tech-story|bug|epic) : pourquoi`) sans changer de sujet. `/fin-story` te les rappelle avec la commande prête à taper (`/nouvelle-story "titre"`…), et le guide de début de session les affiche aussi.

**Guide automatique** : au démarrage, après `/clear` et à la reprise d'une session, un hook affiche tes stories, bugs et epics en cours avec la commande exacte pour reprendre chacun, et les commandes pour commencer. Rien après une compaction. Claude reçoit en même temps la liste des commandes installées : quand il propose une action, il donne la commande exacte à taper, arguments remplis (`/reprendre NEOSAM-5301`).

Passage au dev : le dev reçoit dans Jira la partie 1 de la story, `story.md` et `analysis.md`. L'**Impact map** en tête d'`analysis.md` (fichier:lignes, changement, AC, confiance) est le point de départ de son agent : `/forge story.md` vérifie ce qui a bougé depuis `Code read at` et n'explore que les trous. Le juge note le code contre les AC du PO. Le code applicatif est en **lecture seule** côté PO (`source/`).

Ton expertise compte : Claude vérifie quand tu le contredis, te propose des **requêtes SQL en lecture seule** à lancer pour valider ses hypothèses (il n'a pas accès à la base), et consigne tes résultats. Tes pistes de solution sont bienvenues jusqu'au niveau data model / architecture, marquées « non-binding » : le dev décide.

**Ce kit fixe des réglages par défaut, pas un carcan** : une demande explicite de ta part passe toujours avant (une requête telle que tu la veux, un script, une story plus longue…). Seule limite dure : `source/` en lecture seule, ton choix, que Claude t'explique comment lever si tu le demandes.

Règles d'or : **les fichiers sont la mémoire, pas la conversation** · une session = une story · `main` = référentiel validé, une branche par story, fusionnée à la fin.

**Économie de tokens** (chaque message renvoie toute la conversation) : au plus 3 recherches `neos-code-scout` par message (une seule, au niveau des zones, pour cadrer un epic ; 4 pour une passe d'impact profonde demandée), annoncées ; lecture par plages de lignes, modifications ciblées plutôt que réécriture ; captures de maquette une seule fois, à la fin. Un hook (`session-guard.sh`) prévient quand la conversation dépasse ~100k tokens : Claude propose alors `notes.md` + commit + `/clear` + `/reprendre <KEY>`. Seuil réglable avec `FORGE_SESSION_GUARD_TOKENS` (`0` = désactivé). Un gros lot de documents (dossier, archive) est d'abord inventorié, puis trié par l'agent `neos-doc-scout`, qui renvoie une ligne par document. `INDEX.md`, régénéré par un hook à chaque début de session et à chaque sauvegarde (non versionné), liste stories, bugs et epics avec statut et prochaine étape : Claude le lit au lieu d'ouvrir chaque story.

**Questions numérotées sans ambiguïté** : les questions qui t'attendent sont **Q1**, **Q2**… en fin de message, et gardent leur numéro pendant toute la story (chat, `story.md`, `notes.md`). Les options à choisir sont A, B, C ; les étapes 1, 2, 3 ; le reste en puces. Réponds `Q2 : …`.

Playbooks : `.claude/skills/neos-story/references/` (version agent) et `docs/playbooks/neos-product-ux-playbook.html` (version complète, à ouvrir dans un navigateur).

## Kit PO sur AWS Quick desktop

Le kit PO (pas le pipeline `/forge`) se construit aussi pour AWS Quick desktop : `python3 scripts/build-quick.py
--lang fr` écrit dans `dist/quick/` un dossier `neos-po/` à importer (**Customize → Skills → Create → From
folder**) et les instructions de quatre agents de revue (critique, proposition, livraison, juge) à créer à la
main. Les modèles, règles et commandes viennent de `.claude/` : une seule source. Les commandes se tapent sans
`/` (`nouvelle-story NEOSAM-1234`), les agents de revue tournent dans une nouvelle conversation, les scripts
de mesure sont lancés par la compétence (pas de hooks dans Quick), et tout tourne en mode **Smart**. Guide
d'installation : [`quick/README.md`](quick/README.md) ; plan et faits vérifiés : [`quick/PLAN.md`](quick/PLAN.md).

## Consommation de tokens (kit PO)

Mesuré sur une installation `--po` : à chaque session, environ 3 000 tokens de `CLAUDE.md` et 1 400 tokens de descriptions (agents, skills, commandes), mis en cache. Une relecture en cache coûte un vingtième du prix normal (Opus 5.5 : 0,20 $ contre 4 $ par million de tokens).
- **Aucune commande ne change de modèle dans la session** : le cache appartient à un seul modèle. Une commande en `model: sonnet` lancée au milieu d'une conversation de 80k tokens relit tout sans cache, à environ 0,16 $, contre 0,016 $ en restant sur Opus. Seules les commandes à contexte séparé (`context: fork`, comme `/mesure-story`) choisissent leur modèle (contrôlé par `check.sh`).
- **Le début de session ne lit plus `INDEX.md`** : le hook donne à Claude la liste de ce qui n'est pas Done et des pense-bêtes (environ 150 tokens), même quand le projet compte 100 stories.
- **Les revues se font dans des contextes séparés** : `/revue-story` et `/mesure-story` lisent la story, `CONTEXT.md`, les décisions et le playbook dans leur propre agent. La session ne reçoit que 10 à 15 lignes (avant, `/revue-ux` chargeait le playbook entier dans la conversation).
- Pas changé : les agents forge installés aussi chez le PO (environ 550 tokens en cache, soit 0,0001 $ par message). Ça ne vaut pas une option de plus.

## Tests automatisés (kit PO)

Les tests sont écrits par le **développeur**, E2E compris (plus de QA dans l'équipe). Le PO suggère, le développeur décide, le PO vérifie.
- **Dans la story** : chaque cas de test (`TC01`…) a un **niveau suggéré**, non contraignant : unit (JUnit, Jasmine), API (Bruno), E2E (Playwright, dépôt `neos-playwright`, en 1710×1276) ou manuel. Règle : le niveau le plus bas qui prouve le cas, jamais un E2E pour compenser un test unitaire manquant (QA Strategy). Détail : playbook UX §9.
- **Chez le développeur** : chaque test porte la clé et l'id (`NEOSAM-5216 TC03 garde le filtre après rafraîchissement`). Le testeur forge suit ces règles (structure Arrange/Act/Assert, tests indépendants, services externes simulés). Un E2E à écrire dans `neos-playwright` est listé dans le rapport forge.
- **À la livraison** : `/verifier-livraison <KEY> <branche> [branche E2E]` cherche chaque id dans les tests des deux dépôts, sans rien compiler, et montre le niveau choisi par rapport au niveau suggéré. Il n'y a pas encore de CI qui publie des résultats : colle la sortie de `mvn test`, `ng test` ou du rapport Playwright pour avoir « passé / échoué », sinon il indique « tests non exécutés ».

## Mesures (kit PO)

Les mesures **informent, elles ne bloquent jamais**.
- **Automatiques** (longueur, AC, Impact map, chemins valides au commit lu, fraîcheur, hypothèses contre-vérifiées, corrections, questions du dev) : recalculées par un hook à chaque sauvegarde de `story.md` ou `analysis.md`, dans `metrics.csv`. Claude ne signale que ce qui dérape.
- **Juge indépendant** (`/mesure-story`, lancé aussi à Ready par `/fin-story`) : testabilité, compréhension, couverture, cohérence, UX, notées de 1 à 5 par un agent qui n'a pas vu la conversation.
- **Résultats réels** (`/resultat-story`) : AC validés du premier coup par forge, impacts manqués, bugs de recette dus à un AC manquant.
- **Epics** : le hook signale un cadrage incomplet (problème, direction et son signal, no-go, contraintes, impacts sur le périmètre) et les lignes de niveau code hors pistes ; le juge (`/mesure-story`) note le cadrage (AC vérifiables, compréhension, impacts, cohérence, **altitude**) ; `/verifier-proposition` mesure le résultat : AC couverts, ratio au budget, no-go franchis, impacts ratés par le cadrage, nombre de tours, décision.
- **Bilan mensuel** (`/bilan-mesures`) : les notes prédisent-elles les résultats ? Où Claude se trompe-t-il ?

Script : `.claude/skills/neos-story/scripts/story_metrics.py <dossier> [--csv metrics.csv]`. `install.sh --po` ajoute les hooks (mesures, session-guard) et les règles `source/` à un `settings.json` existant sans rien retirer.

## Évaluations de comportement (kit PO)

`scripts/eval-po.sh` lance de vraies sessions `claude -p` sur une fixture (une décision et une story en cours plantées pour le radar d'impacts, une proposition de dev avec des no-go franchis) et vérifie des critères objectifs : cadre complet, pas de détail de niveau code, D-004 repérée, recommandation Rework, ratio 1,5. `--baseline` rejoue les mêmes demandes sans le kit pour voir ce qu'il apporte. Coûte de vrais tokens (une session Opus par cas) : à lancer après un changement des skills epic, pas à chaque commit (`check.sh` ne vérifie que la structure).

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
| neos-code-scout | recherche de code en lecture seule pour l'analyse d'impact du PO (renvoie des lignes d'Impact map) | Opus 5.5 (medium story et cadrage d'epic, high passe d'impact profonde) | contexte séparé : la session du PO garde les conclusions, pas les fichiers ; Opus pour ne rater aucun impact indirect |
| forge-judge | vérifie chaque AC, note, ship/rework, écrit les leçons, et un **plan de recette** (AC → test qui le prouve, non-régression par risque, confiance) à joindre au ticket | Fable 5.2 | dernier verrou, appelé 1-2 fois |
| neos-delivery-check | côté PO : vérifie une livraison contre les AC et transforme le risque calculé en plan de recette | Opus 5.5 (high) | indépendant du dev ; une erreur ici coûte un bug en production |
| neos-proposal-check | côté PM : vérifie la proposition du dev pour un epic contre le cadrage, recommande Go / Rework / Hold / Stop | Opus 5.5 (high) | n'a écrit ni l'epic ni le plan ; ne juge pas la solution technique, seulement si le plan livre le cadrage |
| neos-story-critic | côté PO : avocat du diable avant Ready (scope NEOS, décisions, autres stories, intégrer ou fusionner avec une fonctionnalité existante, contradictions, ergonomie), au plus 10 constats sourcés | Opus 5.5 (high) | n'a pas écrit la story ; contexte séparé, la session ne reçoit que le tableau |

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
