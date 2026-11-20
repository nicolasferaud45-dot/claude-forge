---
lens: neos-developer
brief: développeur NEOS qui reçoit une story ou un bug du PO et lance /forge dessus
source: .sbxw-artifacts/codemap/
written: 2026-11-20
---

# /forge pour le développeur NEOS

Tu reçois une story ou un bug du PO : `/forge <fichier>` en fait le code, les tests et les revues, avec les critères d'acceptation du PO comme contrat. Voici ce qui t'attend, et où tu décides.

- [[ce-que-tu-recois]] — ce que contient la story ou le bug, et ce que forge en fait
- [[lancer-forge]] — installation, lancement, options, ce qui se passe selon la taille
- [[lire-le-resultat]] — rapport, verdict du juge, ce qui est dans `.forge/`
- [[quand-forge-sarrete]] — plafonds, escalades, et ce qui reste ta décision

## Ce que ce document ne peut pas te dire

La map décrit le comportement du kit, pas son usage réel. Trois points sont absents et ne sont pas devinés ici.

- **Résultats réels.** Aucun run `/forge` complet n'a encore été exécuté : seuls l'installeur et le mécanisme de snapshots ont été testés. Ni durée, ni coût, ni taux de réussite mesurés.
- **Commandes de test.** Forge les découvre dans ton dépôt (le scout les consigne) ; rien n'est connu ici de celles de NEOS.
- **Texte d'erreur Fable.** Le message exact de Claude Code quand Fable est indisponible n'est pas vérifié.
