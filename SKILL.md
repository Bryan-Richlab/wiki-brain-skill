---
name: wiki-brain
description: >
  Transforme les conversations Claude Code en une base de connaissance persistante et interconnectée,
  consultable dans Obsidian. Utilise ce skill quand l'utilisateur veut ingérer des sources, interroger
  ses connaissances accumulées, ou maintenir son wiki personnel.
triggers:
  - /wiki-brain
  - /recall
---

# Wiki-Brain : Une base de connaissance qui s'accumule

Wiki-Brain transforme les conversations en une base de connaissance persistante et interconnectée, consultable dans Obsidian. Il combine le pattern LLM Wiki d'Andrej Karpathy avec Graphify.

## Commandes

- `/wiki-brain` — menu de statut et configuration
- `/wiki-brain ingest <source>` — ajouter une nouvelle source
- `/wiki-brain query` — recherche dans le graphe de connaissances
- `/wiki-brain lint` — vérifications de santé
- `/recall` — revue des activités récentes

## Configuration initiale

L'installation guidée demande :
1. L'emplacement du vault Obsidian
2. La cadence de reconstruction du graphe (tous les 3/7 jours ou manuelle)
3. La fréquence de lint (hebdomadaire / mensuelle / manuelle)
4. L'intégration CLAUDE.md (globale ou spécifique au projet)

Une fois configuré, les paramètres sont enregistrés dans `~/.claude/skills/wiki-brain/config.json` (ignoré par git).

## Structure du vault

```
vault/
├── raw/          # Sources originales — IMMUABLES, ne jamais modifier
├── wiki/         # Pages maintenues par Claude
│   └── index.md  # Catalogue de toutes les pages
├── log.md        # Journal chronologique append-only
└── graphify-out/ # Graphe généré automatiquement
```

## Principes de fonctionnement

- Utilise la syntaxe Obsidian `[[Nom de page]]` de façon agressive pour les liens croisés
- Ajoute des entrées chronologiques dans `log.md` pour toutes les actions importantes
- Ne jamais modifier les fichiers sources dans `raw/`
- Signaler les contradictions plutôt que les résoudre automatiquement
- Mettre à jour `wiki/index.md` à chaque création ou modification de page
- Le hook SessionEnd enregistre automatiquement les conclusions de session

## Commande : ingest

```
/wiki-brain ingest <fichier_ou_url>
```

1. Lis la source (fichier dans `raw/`, URL, ou texte collé)
2. Résume le contenu en une page wiki dans `wiki/`
3. Crée ou mets à jour les pages liées
4. Ajoute des liens croisés `[[Page]]` vers les pages existantes
5. Mets à jour `wiki/index.md`
6. Ajoute une entrée dans `log.md` : `## [YYYY-MM-DD HH:MM] ingest | <titre>`

## Commande : query

```
/wiki-brain query "<question>"
```

1. Lance `graphify query "<question>"` depuis le vault
2. Lis les pages wiki pertinentes retournées
3. Synthétise une réponse basée sur les connaissances accumulées
4. Si la réponse produit une connaissance durable, crée/met à jour une page wiki

## Commande : lint

Vérifie :
- Pages orphelines (aucun lien entrant)
- Liens cassés `[[Page]]` vers des pages inexistantes
- Contradictions entre pages
- Entrées de log manquantes
- `index.md` désynchronisé

Signale les problèmes, ne les résout pas automatiquement. Demande confirmation avant toute modification.

## Commande : doctor

Vérifie :
- `graphify` est installé et accessible
- Le vault existe et est accessible
- `config.json` est valide
- Le hook `session-end.sh` est enregistré
- `wiki/index.md` et `log.md` existent

## Commande : rebuild

Force une reconstruction complète du graphe Graphify, même si la cadence n'est pas atteinte.

## /recall

Affiche les 5 dernières entrées de `log.md` et lit les pages wiki liées.

## Règles de fin de session

Avant de terminer chaque session, ajoute une ligne dans `log.md` :

```
## [YYYY-MM-DD HH:MM] session | <titre de session en 3-8 mots>
Touchées : <pages wiki modifiées, ou "aucune">
```

Si la session a produit une connaissance durable (décisions, apprentissages, changements d'état, problèmes résolus) : mets à jour ou crée les pages wiki pertinentes, puis mets à jour `wiki/index.md`.

Si la session était triviale (correctif ponctuel, tâche routinière) : contente-toi d'ajouter la ligne de log.
