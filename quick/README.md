# Kit PO NEOS — AWS Quick desktop

Le kit PO de Claude Code, construit pour AWS Quick desktop : une compétence (skill) `neos-po` et quatre
agents de revue. Mêmes modèles, mêmes règles, mêmes fichiers dans ton dépôt de stories.

## 1. Construire le paquet (une fois par version)

```bash
python3 scripts/build-quick.py --lang fr
```

Résultat dans `dist/quick/` :
- `neos-po/` — le dossier à importer dans Quick (et le même dossier zippé, `neos-po-quick-fr-<version>.zip`) ;
- `agents/` — les instructions des quatre agents de revue, à créer à la main (étape 4).

## 2. Brancher tes dossiers

Dans Quick : **Customize → Knowledge**, ajoute deux dossiers locaux :
- ton dépôt de stories (celui avec `CONTEXT.md`, `stories/`, `epics/`…), accès **Full** ;
- le code NEOS à lire, accès **Read Only** (il remplace `source/` du kit Claude Code).

## 3. Importer la compétence

**Customize → Skills → Create → From folder**, choisis `dist/quick/neos-po`. Quick garde une copie :
après chaque nouvelle version, supprime **NEOS PO kit** (menu ⋮), réimporte, puis ouvre une nouvelle
conversation. Vérifie avec `List my skills` : la version est dans la description.

## 4. Créer les quatre agents de revue

Pour chacun des fichiers de `dist/quick/agents/` (NEOS Critic, NEOS Proposal Check, NEOS Delivery Check,
NEOS Judge) : **Customize → Agents → Create**, recopie le nom et la description, colle tout ce qui suit la
ligne « Instructions » dans les instructions, donne-lui accès aux deux dossiers de l'étape 2.

Ils tournent toujours dans une **nouvelle conversation** : c'est ce qui les rend indépendants (ils jugent
les fichiers sans avoir vu ta discussion). Le kit te donne le texte à coller, puis tu recolles leur réponse
dans ta conversation principale.

## 5. Mode de réponse : Smart partout

Mets la conversation principale **et** les quatre agents en mode **Smart**. Quick ne laisse pas choisir le
modèle : seul le mode compte, et les stories, revues et analyses d'impact ont besoin de profondeur.

## 6. Utiliser

Ouvre une conversation et tape `aide` : tes stories en cours et les commandes. Les commandes s'écrivent
sans `/` : `nouvelle-story NEOSAM-1234`, `reprendre NEOSAM-1234`, `revue-story`, `fin-story`…
Une conversation = une story.

## Différences avec Claude Code

| Claude Code | AWS Quick |
|---|---|
| `/nouvelle-story …` | `nouvelle-story …` (sans `/`) |
| agents de recherche (code, documents) | la conversation principale lit elle-même, en lecture seule |
| critique, vérifications, juge | agents Quick, dans une nouvelle conversation |
| hooks (mesures, INDEX.md, guide au démarrage) | la compétence lance les scripts elle-même (copiés dans `.neos-po/`) |
| git dans le terminal | via Python si possible, sinon les commandes à lancer toi-même |
| `/clear` | une nouvelle conversation |

## Pas encore vérifié dans Quick

Le test de recette `quick/test/TEST-CASE.md` (dossier jetable créé par `quick/test/prepare-test.sh`)
vérifie ces points et fait écrire à Quick un rapport sur son propre fonctionnement.


- Python sur le poste (`run_python`) voit-il le dossier de travail et git ?
- Les agents personnalisés lisent-ils les dossiers locaux ? Sinon, le kit écrit `review-bundle.md` à joindre.
- Les motifs (`patterns`) déclenchent-ils la compétence sur `aide`, `nouvelle-story`… ?
