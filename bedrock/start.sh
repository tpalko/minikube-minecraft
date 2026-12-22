#!/bin/bash 

. /opt/minecraft/scripts/backup.sh

schedule_backup

cd ${HOME}/server

export ENTRIES=(
  activate-cheats=${ACTIVATE_CHEATS}
  allow-cheats=${ALLOW_CHEATS}
  allow-flight=${ALLOW_FLIGHT}
  gamemode=${GAMEMODE}
  keep-inventory=${KEEP_INVENTORY}
  level-name="${WORLD_NAME}"
  server-ip=
  allow-list=false
  show-coordinates=${SHOW_COORDINATES}
  server-port=19132
  online-mode=false
  default-player-permission-level=${DEFAULT_PLAYER_PERMISSION_LEVEL}
)

fix_properties
  
echo "Starting server.."
./bedrock_server
