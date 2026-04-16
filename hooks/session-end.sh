#!/usr/bin/env bash
# Hook SessionEnd pour wiki-brain
# S'exécute après chaque fin de session Claude Code. Gère :
# - Reconstruction conditionnelle de Graphify (si la cadence est atteinte ET des fichiers ont changé)
# - Rappel de cadence pour le lint (notification macOS uniquement)
# L'enregistrement de la session elle-même est géré par Claude pendant la session, via
# les instructions dans le CLAUDE.md. Ce hook est en shell uniquement — il ne peut pas
# résumer ou ingérer des conversations par lui-même.

set -u

CONFIG="${HOME}/.claude/skills/wiki-brain/config.json"
[ ! -f "$CONFIG" ] && exit 0 # pas encore configuré, ne rien faire

# Lire les champs de config sans nécessiter jq
get() {
  python3 -c "
import json, sys
try:
  c = json.load(open('$CONFIG'))
  v = c.get('$1')
  print(v if v is not None else '')
except Exception:
  print('')
" 2>/dev/null
}

VAULT="$(get vaultPath)"
REBUILD_DAYS="$(get rebuildCadenceDays)"
LINT_DAYS="$(get lintCadenceDays)"
LAST_REBUILD="$(get lastRebuild)"
LAST_LINT="$(get lastLint)"

[ -z "$VAULT" ] && exit 0
[ ! -d "$VAULT" ] && exit 0

NOW_EPOCH=$(date +%s)
DAY_SECONDS=86400

notify() {
  # Notification macOS ; silencieux sur les autres plateformes
  if command -v osascript >/dev/null 2>&1; then
    osascript -e "display notification \"$2\" with title \"wiki-brain\" subtitle \"$1\"" 2>/dev/null || true
  fi
}

days_since() {
  # $1 = date ISO ou "" ; affiche le nombre de jours entiers depuis, ou 99999 si vide
  local d="$1"
  [ -z "$d" ] && echo 99999 && return
  local then_epoch
  then_epoch=$(python3 -c "
import sys, time, datetime
try:
  dt = datetime.datetime.fromisoformat('$d'.replace('Z','+00:00'))
  print(int(dt.timestamp()))
except Exception:
  print(0)
" 2>/dev/null)
  [ -z "$then_epoch" ] || [ "$then_epoch" = "0" ] && echo 99999 && return
  echo $(( (NOW_EPOCH - then_epoch) / DAY_SECONDS ))
}

update_config_field() {
  # $1 = champ, $2 = valeur
  python3 -c "
import json
c = json.load(open('$CONFIG'))
c['$1'] = '$2'
json.dump(c, open('$CONFIG','w'), indent=2)
" 2>/dev/null || true
}

# --- Vérification de la reconstruction Graphify ---
if [ -n "$REBUILD_DAYS" ] && [ "$REBUILD_DAYS" != "0" ]; then
  SINCE_REBUILD=$(days_since "$LAST_REBUILD")
  if [ "$SINCE_REBUILD" -ge "$REBUILD_DAYS" ]; then
    # Vérifier si quelque chose a changé dans wiki/ ou raw/ depuis la dernière reconstruction
    STAMP="$VAULT/graphify-out/.last-rebuild-stamp"
    CHANGED=0
    if [ -f "$STAMP" ]; then
      if find "$VAULT/wiki" "$VAULT/raw" -type f -newer "$STAMP" 2>/dev/null | grep -q .; then
        CHANGED=1
      fi
    else
      CHANGED=1 # pas encore de stamp, première vraie reconstruction
    fi

    if [ "$CHANGED" = "1" ]; then
      notify "Reconstruction du graphe" "Exécution en arrière-plan..."
      (
        cd "$VAULT" && graphify . --wiki --update >/tmp/wiki-brain-rebuild.log 2>&1
        RC=$?
        mkdir -p "$VAULT/graphify-out"
        touch "$STAMP"
        TODAY=$(date +%Y-%m-%d)
        update_config_field lastRebuild "$TODAY"
        if [ "$RC" = "0" ]; then
          notify "Graphe reconstruit" "Le wiki est à jour."
        else
          notify "Reconstruction échouée" "Voir /tmp/wiki-brain-rebuild.log"
        fi
      ) &
    fi
  fi
fi

# --- Rappel de cadence pour le lint ---
# Le lint nécessite le jugement de Claude, donc on ne peut pas le lancer depuis un hook shell.
# À la place, on notifie l'utilisateur que c'est dû.
if [ -n "$LINT_DAYS" ] && [ "$LINT_DAYS" != "0" ]; then
  SINCE_LINT=$(days_since "$LAST_LINT")
  if [ "$SINCE_LINT" -ge "$LINT_DAYS" ]; then
    notify "Lint du wiki dû" "Lance /wiki-brain lint à la prochaine session."
  fi
fi

exit 0
