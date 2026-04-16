# Wiki-Brain : Base de connaissance personnelle

Wiki-Brain est un skill Claude Code qui transforme tes conversations en une base de connaissance qui s'accumule. Plutôt que de traiter chaque échange de façon isolée, il construit un wiki persistant que Claude interroge pour répondre plus vite et plus intelligemment au fil du temps.

## Comment ça fonctionne

**Organisation des connaissances :** Les sources arrivent dans un dossier `raw/`, tandis que Claude maintient des pages synthétisées dans un dossier `wiki/`. Un journal chronologique trace toute l'activité, et Graphify crée un graphe de connaissances interrogeable à travers les fichiers markdown.

**Maintenance automatisée :** Un hook SessionEnd reconstruit le graphe de connaissances selon une cadence choisie (tous les 3 jours, chaque semaine, ou manuellement).

**Commandes principales :**
- `ingest` : ajouter de nouvelles sources
- `query` : rechercher dans les connaissances accumulées
- `recall` : voir les activités récentes
- `lint` : identifier les contradictions, pages orphelines, liens cassés
- `doctor` : vérifier l'état de l'installation

## Prérequis

- Mac / Linux / Windows
- Claude Code
- Python 3
- Obsidian

## Installation

1. Copie ce dossier dans `~/.claude/skills/wiki-brain/`
2. Lance `/wiki-brain` dans Claude Code pour démarrer l'installation guidée
3. Ajoute le hook `session-end.sh` dans ta config Claude Code

## Inspiration

Basé sur le pattern LLM Wiki d'Andrej Karpathy, combiné avec Graphify.

---

> Fork francophone de [tenfoldmarc/wiki-brain-skill](https://github.com/tenfoldmarc/wiki-brain-skill)
