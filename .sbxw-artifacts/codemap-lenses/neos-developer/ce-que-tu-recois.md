# Ce que tu reçois

Le PO te donne la partie 1 de la story dans Jira, plus `story.md` et `analysis.md` ; pour un bug, `bug.md`. Forge les lit comme ton cahier des charges.

## Les AC sont le contrat

Les critères `AC-n` de la story sont copiés mot pour mot dans le brief, et le juge note le code contre eux. L'analyste peut ajouter des `AC-T` techniques, jamais réécrire ceux du PO.

Le testeur écrit les tests d'acceptation depuis ces AC, pas depuis le code : un test ne se contente pas de confirmer ce que le builder a fait.

## L'Impact map est un point de départ

En tête d'`analysis.md`, chaque ligne donne un endroit touché, le changement, l'AC servi et une confiance : verified, inferred ou NOT checked.

Le scout de forge diffe les fichiers listés depuis le commit `Code read at` de la story, n'explore que les trous et indique par ligne si elle tient toujours. Tu peux la contredire : c'est un point de départ, pas un ordre.

## Les pistes du PO ne te lient pas

Les pistes de solution du PO (niveau data model ou architecture) sont étiquetées non contraignantes. L'analyste les copie dans le brief.

L'architecte doit adopter ou rejeter chacune avec une raison technique. Le choix de la solution reste le tien.

## Un bug vaut une story

Pour un bug, le résultat attendu et les cas de test deviennent les AC. Le tableau des causes probables, avec preuve et confiance, amorce le scout comme une Impact map.

Le champ « depuis quand » donne la plage de versions : le scout peut lister les commits entre une version saine et une version en échec.

## Les questions arrivent avant tout agent

Les questions ouvertes de la story te sont posées avant le premier agent. Les questions bloquantes de l'analyse te viennent ensemble, en un seul appel.

Côté PO, tes questions sont consignées dans `questions.md` puis classées : décision du PO, fait, ou décision du développeur.
