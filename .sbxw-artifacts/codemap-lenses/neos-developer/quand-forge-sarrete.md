# Quand forge s'arrête

Chaque boucle a un plafond ; l'atteindre ou ne pas progresser te renvoie la décision, forge ne réessaie pas.

## Les plafonds

Design : 2 tours de révision au plus. Build et tests : 3. Revues : 3. Rework du juge : 1. Une sortie d'agent mal formée est relancée une fois avec l'erreur, puis escaladée.

## Pas de progrès

Si les mêmes findings bloquants reviennent à deux tours d'affilée, forge escalade tout de suite au lieu de boucler.

Un finding que le builder rejette deux fois devient une décision de l'orchestrateur, ou la tienne si c'est une question produit.

## Si Fable manque

Si l'appel Fable échoue (modèle absent du plan, quota, limite de débit), forge relance sur Opus 5.5 en effort `xhigh`, le signale une fois et n'essaie plus Fable pour ce run.

Conséquence : critique et architecture tournent alors sur le même modèle, en contextes séparés ; l'indépendance entre modèles est perdue.

## Ce qui reste à toi

Le choix de la solution, le rejet d'une piste du PO, l'arbitrage quand un plafond est atteint, et tout commit ou push.

Si une story te paraît mal spécifiée, forge ne devine pas : les questions ouvertes remontent avant tout agent. Ta question au PO est consignée par lui avec `/question-dev`, qui prépare sa réponse.
