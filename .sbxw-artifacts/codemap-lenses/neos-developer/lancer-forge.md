# Lancer forge

Installe le kit dans ton projet, lance `/forge <story.md>` depuis une session Opus ou Sonnet, et la taille de la tâche décide des phases exécutées.

## Installation

`./install.sh --neos <projet>` n'installe que le playbook UX NEOS, dans `.claude/forge/ux-playbook.md`, en plus du pipeline. Les skills du PO ne sont pas chargés dans ta session.

`forge-ux` applique ce playbook avant les conseils de design génériques : le code est relu selon les règles avec lesquelles la story a été écrite. Une installation projet ajoute aussi des règles de refus de lecture (build, lockfiles, `.env`).

## Session et options

Lance `/forge` depuis une session Opus (`/model opus`) : l'orchestrateur ne fait que router. Options connues : `--auto`, `--size S|M|L`, `--no-ux`, `--no-security`, `--no-fable`.

`--auto` supprime la validation du plan. `--size` force le tri du scout. `--no-fable` met l'architecte et le juge sur Opus.

## Ce qui tourne selon la taille

Le scout classe la tâche S, M ou L. La story est copiée dans le run dès l'initialisation, avant le scout, pour que le code survey l'oriente.

- **S** : pas d'analyste ni d'architecte ; brief de 5 lignes, 5 étapes au plus, pas de critique ni de validation de plan.
- **M** : analyste, 2 à 3 options de design, 1 tour de critique au plus ; sécurité si sensible, UX si l'interface change.
- **L** : comme M avec 2 tours de critique et sécurité toujours.

## Ta validation du plan

Sauf `--auto` ou taille S, tu vois la décision d'architecture et ses risques avant que le code soit écrit. C'est le moment de rejeter une piste.

## Build et tests en parallèle

Le builder implémente pendant que le testeur écrit les tests d'acceptation. Le builder ne touche jamais aux fichiers du testeur.

Le testeur ne lance pas la suite pendant l'écriture. À la fin, l'orchestrateur la lance lui-même ; si elle est verte, aucun appel au testeur. Sinon, le testeur tranche entre bug de test et bug de code, et le builder corrige.
